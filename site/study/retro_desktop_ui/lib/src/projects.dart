part of '../stint_retro_desktop.dart';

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
                      RetroDesktopPageRoute<void>(builder: builder),
                  detailBuilder: (_, id) => sideBySide
                      ? StintPane.detail(child: _projectPage(id, pushed: false))
                      : _projectPage(id, pushed: true),
                  emptyDetailBuilder: (_) => _Pane(
                    active: false,
                    scroll: false,
                    window: RetroDesktopWindow(
                      title: Text(w.projects),
                      icon: Icon(RetroDesktopGlyphs.fileText),
                      fills: true,
                      child: _centred(
                        Visibility(
                          visible: c.state == DataState.ready,
                          child: RetroDesktopEmptyState(
                            title: Text(w.chooseProject),
                            message: Text(w.chooseProjectHelp),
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
  Widget get _projectTabs => RetroDesktopTabBar(
    selectedIndex: c.projectView.index,
    onChanged: (i) => c.showProjects(ProjectView.values[i]),
    semanticLabel: w.projects,
    tabs: [Text(w.projects), Text(w.team)],
  );

  /// The list pane, with its own notices beside the open project's.
  Widget _listPane(bool sideBySide, Widget child) =>
      notices.list(sideBySide: sideBySide, child: child);

  /// [child] at most [width] wide, at the window's start.
  Widget _measured(double width, Widget child) => Align(
    alignment: AlignmentDirectional.topStart,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: child,
    ),
  );

  /// The projects under their clients: a tree on a wide window, a group of
  /// rows for each client on a phone.
  Widget _projectList({required bool tree}) => _Pane(
    active: c.openedProject == null,
    window: RetroDesktopWindow(
      title: Text(w.projects),
      icon: Icon(LucideIcons.folderKanban),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12.0,
        children: [
          _projectTabs,
          data(
            () => tree
                ? RetroDesktopTreeView<String>(
                    controller: projectTree.controller,
                    labelOf: projectTree.labelOf,
                    onActivate: projectTree.activate,
                    semanticLabel: w.projectsByClient,
                    iconOf: (node) => Icon(
                      projectTree.controller.hasChildren(node)
                          ? RetroDesktopGlyphs.folder
                          : RetroDesktopGlyphs.fileText,
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 20.0,
                    children: [
                      for (final client in c.clientsWithWork)
                        _clientGroup(client.id, [
                          for (final plan in c.projectsFor(client.id))
                            RetroDesktopListTile(
                              title: Text(c.projectName(plan.project)),
                              subtitle: Text(_projectLine(plan)),
                              trailing: _people(plan, most: 3),
                              selected: plan.project == c.openedProject,
                              onPressed: () => c.openProject(plan.project),
                            ),
                        ]),
                    ],
                  ),
          ),
        ],
      ),
    ),
  );

  /// A client's projects under its name.
  Widget _clientGroup(String client, List<Widget> rows) =>
      RetroDesktopListSection(
        title: Text(c.clientName(client)),
        children: rows,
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
      child: RetroDesktopAvatarGroup(
        children: [
          for (final person in plan.members.take(most))
            RetroDesktopAvatar(_initials(c.personName(person)), size: 28),
          if (plan.members.length > most)
            RetroDesktopAvatar(
              '+${w.number(plan.members.length - most)}',
              size: 28,
            ),
        ],
      ),
    ),
  );

  /// [child], with [person]'s facts named in a tooltip as a pointer rests
  /// on it (the Team tab has the rest).
  Widget _personCard(String person, Widget child) => KeyedSubtree(
    key: ValueKey('person-$person'),
    child: RetroDesktopTooltip(message: c.personName(person), child: child),
  );

  /// A section's name on a project's page.
  Widget _heading(String text) => Semantics(
    header: true,
    child: Text(text, style: RetroDesktopTheme.of(context).textTheme.head),
  );

  /// A project's page: its client and stage, its budget against the hours
  /// used, its dates, its hours week by week, its people and its tasks.
  /// [pushed]: a page over the list, with a key back to it.
  Widget _projectPage(String id, {required bool pushed}) => ListenableBuilder(
    listenable: budget,
    builder: (ctx, _) {
      if (c.data.plans[id] == null) return const SizedBox.shrink();
      final plan = c.planOf(id), used = c.minutesOn(id);
      final t = RetroDesktopTheme.of(ctx);
      final next = plan.stage.next;
      final chart = c.chartOf(id);
      final wide = MediaQuery.sizeOf(ctx).width >= 600;
      final budgetField = RetroDesktopInputGroup(
        controller: budget.showing(id),
        labelText: w.budget,
        suffix: w.hoursUnit,
        keyboardType: TextInputType.number,
        errorText: budget.error,
        onChanged: budget.changed,
      );
      final meter = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          Semantics(
            label: w.hoursUsed,
            value: w.usedOfBudget(used, plan.budget),
            child: ExcludeSemantics(
              child: RetroDesktopMeter(
                label: Text(w.hoursUsed),
                value: math.min(used, plan.budget) / 60,
                max: plan.budget / 60,
              ),
            ),
          ),
          ExcludeSemantics(
            child: Text(
              w.usedOfBudget(used, plan.budget),
              style: desk.textTheme.meta,
            ),
          ),
        ],
      );
      Widget picker({String? labelText, VoidCallback? chosen}) =>
          RetroDesktopDateRangePicker(
            labelText: labelText,
            value: RawDateRange(plan.start, plan.end),
            firstDate: DateTime(2026),
            lastDate: DateTime(2027, 12, 31),
            onChanged: (range) {
              if (range?.end case final end?) {
                c.setDates(id, range!.start, end);
                chosen?.call();
              }
            },
          );
      final dates = wide
          ? picker(labelText: w.dates)
          : _FoldedDates(
              key: ValueKey('dates-$id'),
              title: w.dates,
              range: w.dateRange(plan.start, plan.end),
              picker: (chosen) => picker(chosen: chosen),
            );
      return PopScope<Object?>(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) c.openProject(null);
        },
        child: _Pane(
          active: true,
          window: RetroDesktopWindow(
            title: Text(c.projectName(id)),
            icon: Icon(LucideIcons.folderKanban),
            onClose: () => c.openProject(null),
            child: _measured(
              720,
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 20.0,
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
                              style: t.textTheme.meta,
                            ),
                          ),
                          _people(plan),
                        ],
                      ),
                      RetroDesktopStepProgress(
                        count: ProjectStage.values.length,
                        currentStep: plan.stage.index,
                        name: w.stageName(plan.stage),
                      ),
                      if (next != null)
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: RetroDesktopButton(
                            Text(w.moveTo(next)),
                            onPressed: () => c.advanceStage(id),
                          ),
                        ),
                    ],
                  ),
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 20.0,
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
                      RetroDesktopAreaChart(
                        height: 200,
                        semanticLabel: w.hoursToDate,
                        labels: chart.labels,
                        series: [
                          RetroDesktopChartSeries(w.hoursSeries, chart.hours),
                          RetroDesktopChartSeries(w.budget, chart.budget),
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
                        spacing: 20.0,
                        runSpacing: 6.0,
                        children: [
                          for (final (i, person) in plan.members.indexed)
                            _personCard(
                              person,
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                spacing: 6.0,
                                children: [
                                  ExcludeSemantics(
                                    child: RetroDesktopAvatar(
                                      _initials(c.personName(person)),
                                      size: 28,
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
                                      style: t.textTheme.body,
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
                        style: t.textTheme.body,
                      ),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: RetroDesktopButton(
                          Text(w.showTasks),
                          onPressed: () => c.showProjectTasks(id),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );

  /// The team: each teammate's role, what they are on now and their week.
  Widget _teamPage() => _Pane(
    active: c.openedProject == null,
    window: RetroDesktopWindow(
      title: Text(w.projects),
      icon: Icon(LucideIcons.folderKanban),
      child: _measured(
        720,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12.0,
          children: [
            _projectTabs,
            data(
              () => RetroDesktopListSection(
                children: [
                  for (final person in team)
                    RetroDesktopListTile(
                      leading: ExcludeSemantics(
                        child: RetroDesktopAvatar(
                          _initials(c.personName(person.id)),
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
  Widget build(BuildContext context) => RetroDesktopDisclosure(
    title: Text(widget.title),
    subtitle: Text(widget.range),
    expanded: _open,
    onExpansionChanged: (open) => setState(() => _open = open),
    child: widget.picker(_fold),
  );
}
