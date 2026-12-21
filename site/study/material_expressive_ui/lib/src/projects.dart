part of '../stint_material_expressive.dart';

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
                        ? StintPane.list(child: _projectList(tree: false))
                        : _projectList(tree: false),
                  ),
                  detailRouteBuilder: (builder) =>
                      ExpressivePageRoute<void>(builder: builder),
                  detailBuilder: (_, id) => sideBySide
                      ? StintPane.detail(child: _projectPage(id, pushed: false))
                      : _projectPage(id, pushed: true),
                  emptyDetailBuilder: (_) => ExpressiveScaffold(
                    topBar: ExpressiveAppBar.none,
                    scroll: false,
                    body: _centred(
                      Visibility(
                        visible: c.state == DataState.ready,
                        child: ExpressiveEmptyState(
                          icon: Icon(ExpressiveSymbols.folderOpen),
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
  Widget get _projectTabs => ExpressiveTabBar(
    selectedIndex: c.projectView.index,
    onChanged: (i) => c.showProjects(ProjectView.values[i]),
    tabs: [
      ExpressiveTab(label: Text(w.projects)),
      ExpressiveTab(label: Text(w.team)),
    ],
  );

  /// The place's bar.
  Widget get _projectsBar =>
      ExpressiveAppBar(title: Text(w.projects), actions: [commandKey]);

  /// The list pane, with its own notices beside the open project's.
  Widget _listPane(bool sideBySide, Widget child) =>
      notices.list(sideBySide: sideBySide, child: child);

  /// [child] at most [width] wide, at the page's start.
  Widget _measured(double width, Widget child) => Align(
    alignment: AlignmentDirectional.topStart,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: child,
    ),
  );

  /// The projects under their clients: a group of rows for each client.
  Widget _projectList({required bool tree}) => ExpressiveScaffold(
    topBar: _projectsBar,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16.0,
      children: [
        _projectTabs,
        data(
          () => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 24.0,
            children: [
              for (final client in c.clientsWithWork)
                _clientGroup(client.id, [
                  for (final plan in c.projectsFor(client.id))
                    ExpressiveListTile(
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
      ExpressiveListSection(header: Text(c.clientName(client)), children: rows);

  /// The line under a project's name: its stage and its hours of the budget.
  String _projectLine(ProjectPlan plan) => w.metaLine([
    w.stageName(plan.stage),
    w.usedOfBudget(c.minutesOn(plan.project), plan.budget),
  ]);

  /// The people on [plan], their avatars overlapping, the lead first.
  Widget _people(ProjectPlan plan, {int most = 4}) => Semantics(
    label: w.peopleOn(c.peopleOn(plan.project)),
    child: ExcludeSemantics(
      child: ExpressiveAvatarGroup(
        members: [
          for (final person in plan.members)
            ExpressiveAvatarGroupMember(c.personName(person)),
        ],
        max: most,
      ),
    ),
  );

  /// [child], with [person]'s facts named in a tooltip as a pointer rests
  /// on it (the Team tab has the rest).
  Widget _personCard(String person, Widget child) => KeyedSubtree(
    key: ValueKey('person-$person'),
    child: ExpressiveTooltip.plain(
      message: Text(c.personName(person)),
      child: child,
    ),
  );

  /// A section's name on a project's page.
  Widget _heading(String text) => _Heading(text);

  /// A project's page: its client and stage, its budget against the hours
  /// used, its dates, its hours week by week, its people and its tasks.
  /// [pushed]: a page over the list, with a key back to it.
  Widget _projectPage(String id, {required bool pushed}) => ListenableBuilder(
    listenable: budget,
    builder: (ctx, _) {
      if (c.data.plans[id] == null) return const SizedBox.shrink();
      final plan = c.planOf(id), used = c.minutesOn(id);
      final t = ctx.expressiveTheme;
      final next = plan.stage.next;
      final chart = c.chartOf(id);
      final wide = MediaQuery.sizeOf(ctx).width >= 600;
      final budgetField = ExpressiveFormField(
        labelText: w.budget,
        errorText: budget.error,
        child: ExpressiveInputGroup(
          semanticLabel: w.budget,
          controller: budget.showing(id),
          trailing: [ExpressiveInputGroup.text(w.hoursUnit)],
          keyboardType: TextInputType.number,
          isError: budget.error != null,
          onChanged: budget.changed,
        ),
      );
      final meter = Semantics(
        label: w.hoursUsed,
        value: w.usedOfBudget(used, plan.budget),
        child: ExcludeSemantics(
          child: ExpressiveMeter(
            label: Text(
              w.hoursUsed,
              style: t.type.labelLarge.copyWith(color: t.colors.onSurface),
            ),
            value: used / 60,
            limit: plan.budget / 60,
            format: (hours) => w.wholeHoursFormat.format(
              hours,
              RawWidgetsLocalizations.of(ctx),
            ),
          ),
        ),
      );
      Future<void> pickDates() async {
        final range = await showExpressiveDateRangePicker(
          context: ctx,
          title: w.dates,
          initialStart: plan.start,
          initialEnd: plan.end,
          firstDate: DateTime(2026),
          lastDate: DateTime(2027, 12, 31),
          currentDate: studyToday,
          confirmLabel: w.apply,
          dismissLabel: w.cancel,
        );
        if (range == null || !mounted) return;
        c.setDates(id, range.start, range.end);
      }

      final dates = ExpressiveFormField(
        labelText: w.dates,
        // The docked date field's way: the range in a read-only field, as the
        // budget beside it; a press on it, or its calendar button, raises
        // Material's range picker in its dialog.
        child: _RangeText(
          text: w.dateRange(plan.start, plan.end),
          builder: (text) => ExpressiveTextField(
            controller: text,
            kind: ExpressiveTextFieldKind.outlined,
            readOnly: true,
            onTap: pickDates,
            trailing: ExpressiveIconButton(
              const ExpressiveGlyph(RawGlyph.calendar),
              onPressed: pickDates,
              semanticLabel: RawWidgetsLocalizations.of(ctx)
                  .dateRangePickerHelpText,
            ),
          ),
        ),
      );
      return PopScope<Object?>(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) c.openProject(null);
        },
        child: ExpressiveScaffold(
          topBar: ExpressiveAppBar(
            title: Text(c.projectName(id)),
            leading: pushed
                ? icon(
                    ExpressiveSymbols.arrowBack,
                    w.back,
                    () => c.openProject(null),
                  )
                : null,
            actions: [if (pushed) commandKey],
          ),
          body: _measured(
            720,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 24.0,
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
                            style: t.type.bodyMedium.copyWith(
                              color: t.colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        _people(plan),
                      ],
                    ),
                    ExpressiveStepProgress(
                      count: ProjectStage.values.length,
                      currentStep: plan.stage.index,
                      labels: [
                        for (final stage in ProjectStage.values)
                          w.stageName(stage),
                      ],
                    ),
                    if (next != null)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: ExpressiveOutlinedButton(
                          icon: Icon(ExpressiveSymbols.arrowForward),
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
                    spacing: 16.0,
                    children: [budgetField, dates, meter],
                  ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16.0,
                  children: [
                    _heading(w.hoursToDate),
                    ExpressiveAreaChart(
                      semanticLabel: w.hoursToDate,
                      points: [
                        for (final (i, label) in chart.labels.indexed)
                          ExpressiveChartPoint(label, chart.hours[i]),
                      ],
                      highlight: chart.labels.length - 1,
                      target: ExpressiveChartTarget(
                        plan.budget / 60,
                        label: w.budget,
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
                                  child: ExpressiveAvatar(
                                    name: c.personName(person),
                                    size: ExpressiveAvatarSize.small,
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
                                    style: t.type.bodyLarge,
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
                      style: t.type.bodyLarge,
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: ExpressiveOutlinedButton(
                        icon: Icon(ExpressiveSymbols.checklist),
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
  Widget _teamPage() => ExpressiveScaffold(
    topBar: _projectsBar,
    body: _measured(
      720,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16.0,
        children: [
          _projectTabs,
          data(
            () => ExpressiveListSection(
              children: [
                for (final person in team)
                  ExpressiveListTile(
                    leading: ExcludeSemantics(
                      child: ExpressiveAvatar(name: c.personName(person.id)),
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
