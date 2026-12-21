part of '../stint_frosted.dart';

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
                if (c.projectView == ProjectView.team) return _teamPage();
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
                      FrostedPageRoute<void>(builder: builder),
                  detailBuilder: (_, id) => sideBySide
                      ? StintPane.detail(child: _projectPage(id, pushed: false))
                      : _projectPage(id, pushed: true),
                  emptyDetailBuilder: (_) => FrostedScaffold(
                    lights: true,
                    topBar: FrostedAppBar(title: Text(w.projects)),
                    scroll: false,
                    body: _centred(
                      Visibility(
                        visible: c.state == DataState.ready,
                        child: FrostedEmptyState(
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
  Widget get _projectTabs => FrostedTabBar(
    selectedIndex: c.projectView.index,
    onChanged: (i) => c.showProjects(ProjectView.values[i]),
    semanticLabel: w.projects,
    tabs: [Text(w.projects), Text(w.team)],
  );

  /// The place's bar.
  Widget get _projectsBar =>
      FrostedAppBar(title: Text(w.projects), actions: [command]);

  /// The list pane: Frosted's panes stand side by side with no seam.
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
  Widget _projectList({required bool tree}) => FrostedScaffold(
    lights: true,
    topBar: _projectsBar,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12.0,
      children: [
        _projectTabs,
        data(
          () => tree
              ? FrostedTreeView<String>(
                  controller: projectTree.controller,
                  labelOf: projectTree.labelOf,
                  onActivate: projectTree.activate,
                  semanticLabel: w.projectsByClient,
                  leadingOf: (node) => Icon(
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
                          FrostedListTile(
                            title: Text(c.projectName(plan.project)),
                            meta: Text(_projectLine(plan)),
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
  Widget _clientGroup(String client, List<Widget> rows) =>
      FrostedListSection(title: Text(c.clientName(client)), rows: rows);

  /// The line under a project's name: its stage and its hours of the budget.
  String _projectLine(ProjectPlan plan) => w.metaLine([
    w.stageName(plan.stage),
    w.usedOfBudget(c.minutesOn(plan.project), plan.budget),
  ]);

  /// The people on [plan], their avatars overlapping, the lead first.
  Widget _people(ProjectPlan plan, {int most = 4}) => Semantics(
    label: w.peopleOn(c.peopleOn(plan.project)),
    child: ExcludeSemantics(
      child: FrostedAvatarGroup(
        [for (final person in plan.members) c.personName(person)],
        max: most,
        size: 32,
      ),
    ),
  );

  /// [child], with [person]'s facts in a card as a pointer rests on it.
  Widget _personCard(String person, Widget child) => KeyedSubtree(
    key: ValueKey('person-$person'),
    child: FrostedHoverCard(content: _personFacts(person), child: child),
  );

  /// Who [person] is, what they are on now and their week so far.
  Widget _personFacts(String person) {
    final t = context.frostedTheme;
    final type = t.textTheme, colors = t.colorScheme;
    final task = c.currentTask(person);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 8.0,
      children: [
        Text(c.personName(person), style: type.titleMedium),
        Text(
          c.roleOf(person),
          style: type.bodySmall.copyWith(color: colors.textSecondary),
        ),
        Text(
          task == null ? w.noTimerRunning : w.nowOn(w.text(task.title)),
          style: type.bodyMedium,
        ),
        Text(
          w.weekHours(c.weekMinutesOf(person)),
          style: type.bodySmall.copyWith(color: colors.textSecondary),
        ),
      ],
    );
  }

  /// A section's name on a project's page.
  Widget _heading(String text) => Semantics(
    header: true,
    child: Text(text, style: context.frostedTheme.textTheme.titleMedium),
  );

  /// A project's page: its client and stage, its budget against the hours
  /// used, its dates, its hours week by week, its people and its tasks.
  /// [pushed]: a page over the list, with a key back to it.
  Widget _projectPage(String id, {required bool pushed}) => ListenableBuilder(
    listenable: budget,
    builder: (ctx, _) {
      if (c.data.plans[id] == null) return const SizedBox.shrink();
      final plan = c.planOf(id), used = c.minutesOn(id);
      final t = ctx.frostedTheme;
      final type = t.textTheme, colors = t.colorScheme;
      final next = plan.stage.next;
      final chart = c.chartOf(id);
      final wide = MediaQuery.sizeOf(ctx).width >= 600;
      final budgetField = FrostedInputGroup(
        controller: budget.showing(id),
        labelText: w.budget,
        suffix: Text(w.hoursUnit),
        keyboardType: TextInputType.number,
        errorText: budget.error,
        onChanged: budget.changed,
      );
      final meter = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8.0,
        children: [
          ExcludeSemantics(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12.0,
              children: [
                Text(w.hoursUsed, style: type.labelMedium),
                Text(
                  w.usedOfBudget(used, plan.budget),
                  style: type.bodySmall.copyWith(color: colors.textSecondary),
                ),
              ],
            ),
          ),
          FrostedMeter(
            plan.budget == 0 ? 0 : used / plan.budget,
            hue: glass.hue(1),
            over: used > plan.budget,
            label: '${w.hoursUsed}, ${w.usedOfBudget(used, plan.budget)}',
          ),
        ],
      );
      Widget picker([VoidCallback? chosen]) => FrostedDateRangePicker(
        months: 1,
        firstDate: DateTime(2026),
        lastDate: DateTime(2027, 12, 31),
        currentDate: studyToday,
        value: RawDateRange(plan.start, plan.end),
        onChanged: (range) {
          if (range.end case final end?) {
            c.setDates(id, range.start, end);
            chosen?.call();
          }
        },
      );
      final dates = wide
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8.0,
              children: [
                Text(w.dates, style: type.labelMedium),
                picker(),
              ],
            )
          : _FoldedDates(
              key: ValueKey('dates-$id'),
              title: w.dates,
              range: w.dateRange(plan.start, plan.end),
              picker: picker,
            );
      return PopScope<Object?>(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) c.openProject(null);
        },
        child: FrostedScaffold(
          lights: true,
          topBar: FrostedAppBar(
            title: Text(c.projectName(id)),
            leading: pushed
                ? _IconAct(
                    icon: LucideIcons.chevronLeftDir,
                    label: w.back,
                    act: () => c.openProject(null),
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
                            style: type.bodySmall.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                        _people(plan),
                      ],
                    ),
                    FrostedStepProgress(
                      count: ProjectStage.values.length,
                      currentStep: plan.stage.index,
                      name: Text(w.stageName(plan.stage)),
                    ),
                    if (next != null)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: FrostedButton(
                          icon: const Icon(LucideIcons.arrowRightDir),
                          onPressed: () => c.advanceStage(id),
                          child: Text(w.moveTo(next)),
                        ),
                      ),
                  ],
                ),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 24.0,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 12.0,
                          children: [budgetField, meter],
                        ),
                      ),
                      Expanded(child: dates),
                    ],
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12.0,
                    children: [budgetField, meter, dates],
                  ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12.0,
                  children: [
                    _heading(w.hoursToDate),
                    FrostedAreaChart(
                      height: 220,
                      label: w.hoursToDate,
                      labels: chart.labels,
                      series: [
                        FrostedChartSeries(w.hoursSeries, chart.hours),
                        FrostedChartSeries(w.budget, chart.budget),
                      ],
                      format: (hours) => w.wholeHoursFormat.format(
                        hours,
                        RawWidgetsLocalizations.of(ctx),
                      ),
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
                                  child: FrostedAvatar(
                                    _initials(c.personName(person)),
                                    size: FrostedAvatarSize.small,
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
                                    style: type.bodyMedium,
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
                    Text(
                      w.openTaskCount(c.openTasksIn(id)),
                      style: type.bodyMedium,
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FrostedButton(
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
  Widget _teamPage() => FrostedScaffold(
    lights: true,
    topBar: _projectsBar,
    body: _measured(
      720,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12.0,
        children: [
          _projectTabs,
          data(
            () => FrostedListSection(
              rows: [
                for (final person in team)
                  FrostedListTile(
                    leading: ExcludeSemantics(
                      child: FrostedAvatar(
                        _initials(c.personName(person.id)),
                        size: FrostedAvatarSize.small,
                      ),
                    ),
                    title: Text(c.personName(person.id)),
                    meta: Column(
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
        ],
      ),
    ),
  );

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

/// A project's dates on a phone: folded behind their line, as in iOS's
/// event editor. A tap opens the calendar in place; it folds again once the
/// range is chosen.
class _FoldedDates extends StatefulWidget {
  const _FoldedDates({
    super.key,
    required this.title,
    required this.range,
    required this.picker,
  });

  /// The line's name.
  final String title;

  /// The range chosen, in words.
  final String range;

  /// The calendar, told to fold once a range is chosen.
  final Widget Function(VoidCallback chosen) picker;

  @override
  State<_FoldedDates> createState() => _FoldedDatesState();
}

class _FoldedDatesState extends State<_FoldedDates> {
  bool _open = false;

  void _fold() => setState(() => _open = false);

  @override
  Widget build(BuildContext context) => FrostedDisclosure(
    title: Text(widget.title),
    meta: Text(widget.range),
    expanded: _open,
    onExpansionChanged: (open) => setState(() => _open = open),
    child: widget.picker(_fold),
  );
}
