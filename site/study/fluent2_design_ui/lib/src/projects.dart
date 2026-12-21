part of '../stint_fluent2_design.dart';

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
                      Fluent2PageRoute<void>(builder: builder),
                  detailBuilder: (_, id) => sideBySide
                      ? StintPane.detail(child: _projectPage(id, pushed: false))
                      : _projectPage(id, pushed: true),
                  emptyDetailBuilder: (_) => Fluent2Scaffold(
                    topBar: Fluent2AppBar(title: Text(w.projects)),
                    scroll: false,
                    body: _centred(
                      Visibility(
                        visible: c.state == DataState.ready,
                        child: Fluent2EmptyState(
                          icon: const Fluent2Icon(Fluent2Icons.folder),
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
  Widget get _projectTabs => Fluent2TabList(
    selectedIndex: c.projectView.index,
    onChanged: (i) => c.showProjects(ProjectView.values[i]),
    semanticLabel: w.projects,
    tabs: [Text(w.projects), Text(w.team)],
  );

  /// The place's bar.
  Widget get _projectsBar =>
      Fluent2AppBar(title: Text(w.projects), actions: [commands]);

  /// The list pane: Fluent2's panes stand side by side with no seam.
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
  Widget _projectList({required bool tree}) => Fluent2Scaffold(
    topBar: _projectsBar,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12.0,
      children: [
        _projectTabs,
        data(
          () => tree
              ? Fluent2Tree<String?>(
                  semanticLabel: w.projectsByClient,
                  value: c.openedProject,
                  initiallyExpanded: {
                    for (final client in c.clientsWithWork) client.id,
                  },
                  // A client's row opens and closes itself.
                  onChanged: (node) {
                    if (node != null && c.projectsFor(node).isEmpty) {
                      c.openProject(node);
                    }
                  },
                  items: [
                    for (final client in c.clientsWithWork)
                      Fluent2TreeItem<String?>(
                        client.id,
                        c.nodeName(client.id),
                        icon: const Fluent2Icon(Fluent2Icons.building),
                        children: [
                          for (final plan in c.projectsFor(client.id))
                            Fluent2TreeItem<String?>(
                              plan.project,
                              c.nodeName(plan.project),
                              icon: const Fluent2Icon(Fluent2Icons.folder),
                            ),
                        ],
                      ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 24.0,
                  children: [
                    for (final client in c.clientsWithWork)
                      _clientGroup(client.id, [
                        for (final plan in c.projectsFor(client.id))
                          Fluent2ListItem(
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
  );

  /// A client's projects under its name.
  Widget _clientGroup(String client, List<Widget> rows) =>
      Fluent2ListGroup(title: Text(c.clientName(client)), children: rows);

  /// The line under a project's name: its stage and its hours of the budget.
  String _projectLine(ProjectPlan plan) => w.metaLine([
    w.stageName(plan.stage),
    w.usedOfBudget(c.minutesOn(plan.project), plan.budget),
  ]);

  /// The people on [plan], their avatars overlapping, the lead first.
  Widget _people(ProjectPlan plan, {int most = 4}) => Semantics(
    label: w.peopleOn(c.peopleOn(plan.project)),
    child: ExcludeSemantics(
      child: Fluent2AvatarGroup(
        people: [
          for (final person in plan.members)
            Fluent2AvatarPerson(c.personName(person)),
        ],
        max: most,
        size: 28,
      ),
    ),
  );

  /// [child], with [person]'s facts in a card as a pointer rests on it.
  Widget _personCard(String person, Widget child) => KeyedSubtree(
    key: ValueKey('person-$person'),
    child: Fluent2Popover(
      openOnHover: true,
      semanticLabel: c.personName(person),
      trigger: (_, _) => child,
      content: _personFacts(person),
    ),
  );

  /// Who [person] is, what they are on now and their week so far.
  Widget _personFacts(String person) {
    final t = context.fluent2Theme;
    final task = c.currentTask(person);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 8.0,
      children: [
        Text(c.personName(person), style: t.body1Strong),
        Text(c.roleOf(person), style: t.caption1.c(t.textSecondary)),
        Text(
          task == null ? w.noTimerRunning : w.nowOn(w.text(task.title)),
          style: t.body1,
        ),
        Text(
          w.weekHours(c.weekMinutesOf(person)),
          style: t.caption1.c(t.textSecondary),
        ),
      ],
    );
  }

  /// A section's name on a project's page.
  Widget _heading(String text) => Semantics(
    header: true,
    child: Text(text, style: context.fluent2Theme.subtitle2),
  );

  /// A project's page: its client and stage, its budget against the hours
  /// used, its dates, its hours week by week, its people and its tasks.
  /// [pushed]: a page over the list, with a key back to it.
  Widget _projectPage(String id, {required bool pushed}) => ListenableBuilder(
    listenable: budget,
    builder: (ctx, _) {
      if (c.data.plans[id] == null) return const SizedBox.shrink();
      final plan = c.planOf(id), used = c.minutesOn(id);
      final t = ctx.fluent2Theme;
      final next = plan.stage.next;
      final chart = c.chartOf(id);
      final wide = MediaQuery.sizeOf(ctx).width >= 600;
      final budgetField = Fluent2FormField(
        labelText: w.budget,
        validationMessage: budget.error,
        child: Fluent2InputGroup(
          semanticLabel: w.budget,
          controller: budget.showing(id),
          suffix: Text(w.hoursUnit),
          invalid: budget.error != null,
          onChanged: budget.changed,
        ),
      );
      final meter = Fluent2ProgressBar(
        value: math.min(used, plan.budget) / 60,
        max: plan.budget / 60,
        color: used > plan.budget
            ? Fluent2ProgressColor.warning
            : Fluent2ProgressColor.brand,
        label: Text(w.hoursUsed),
        hint: Text(w.usedOfBudget(used, plan.budget)),
      );
      Future<void> pickDates() async {
        final range = await showFluent2DateRangePicker(
          ctx,
          title: w.dates,
          firstDate: DateTime(2026),
          lastDate: DateTime(2027, 12, 31),
          initial: RawDateRange(plan.start, plan.end),
        );
        if (range == null || !mounted) return;
        if (range.end case final end?) c.setDates(id, range.start, end);
      }

      final dates = Fluent2FormField(
        labelText: w.dates,
        // Fluent's date field: the range in a read-only input, as the budget
        // beside it, its calendar button raising the range picker in
        // Fluent's dialog.
        child: _RangeText(
          text: w.dateRange(plan.start, plan.end),
          builder: (text) => Fluent2TextField(
            semanticLabel: w.dates,
            controller: text,
            readOnly: true,
            trailing: Fluent2IconButton(
              const Fluent2Icon(Fluent2Icons.calendarLtr),
              size: Fluent2ButtonSize.small,
              semanticLabel: Fluent2Localizations.of(ctx).chooseDates,
              onPressed: pickDates,
            ),
          ),
        ),
      );
      return PopScope<Object?>(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) c.openProject(null);
        },
        child: Fluent2Scaffold(
          topBar: Fluent2AppBar(
            title: Text(c.projectName(id)),
            leading: pushed
                ? icon(
                    Fluent2Icons.arrowLeft,
                    w.back,
                    () => c.openProject(null),
                  )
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
                            style: t.caption1.c(t.textSecondary),
                          ),
                        ),
                        _people(plan),
                      ],
                    ),
                    Fluent2StepProgress(
                      count: ProjectStage.values.length,
                      currentStep: plan.stage.index,
                      name: w.stageName(plan.stage),
                    ),
                    if (next != null)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Fluent2Button(
                          icon: const Fluent2Icon(Fluent2Icons.arrowRight),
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
                    Fluent2AreaChart(
                      height: 220,
                      labels: chart.labels,
                      series: [
                        Fluent2ChartSeries(w.hoursSeries, chart.hours),
                        Fluent2ChartSeries(w.budget, chart.budget),
                      ],
                      valueLabel: (hours) => w.wholeHoursFormat.format(
                        hours,
                        RawWidgetsLocalizations.of(ctx),
                      ),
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
                                  child: Fluent2Avatar(
                                    name: c.personName(person),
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
                                    style: t.body1,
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
                    Text(w.openTaskCount(c.openTasksIn(id)), style: t.body1),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Fluent2Button(
                        icon: const Fluent2Icon(Fluent2Icons.taskListLtr),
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
  Widget _teamPage() => Fluent2Scaffold(
    topBar: _projectsBar,
    body: _measured(
      720,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12.0,
        children: [
          _projectTabs,
          data(
            () => Fluent2ListGroup(
              children: [
                for (final person in team)
                  Fluent2ListItem(
                    leading: ExcludeSemantics(
                      child: Fluent2Avatar(
                        name: c.personName(person.id),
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
  );

  /// What [person] is on now.
  String _nowOf(String person) => switch (c.currentTask(person)) {
    final task? => w.nowOn(w.text(task.title)),
    null => w.noTimerRunning,
  };
}

/// A read-only field's text kept to [text]: the dates, chosen in a dialog,
/// shown in a field as the budget beside them is.
class _RangeText extends StatefulWidget {
  const _RangeText({required this.text, required this.builder});

  final String text;
  final Widget Function(TextEditingController text) builder;

  @override
  State<_RangeText> createState() => _RangeTextState();
}

class _RangeTextState extends State<_RangeText> {
  late final TextEditingController _text = TextEditingController(
    text: widget.text,
  );

  @override
  void didUpdateWidget(_RangeText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) _text.text = widget.text;
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_text);
}
