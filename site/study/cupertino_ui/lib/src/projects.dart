part of '../stint_cupertino.dart';

/// The list of projects beside the open one.
const double _listWidth = 342;

extension _Projects on _Desk {
  /// Projects: the projects by client and, on a wide window, the one open
  /// beside them, each column under its own bar; or the team.
  Widget projectsPlace(bool wide) {
    if (c.projectView == ProjectView.team) return _teamPage(wide);
    final id = c.openedProject;
    final open = id != null && c.data.plans[id] != null;
    final page = open
        ? _projectPage(id)
        : Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                w.chooseProject,
                textAlign: TextAlign.center,
                style: TextStyle(color: _secondaryInk(context)),
              ),
            ),
          );
    if (!wide) return open ? page : _projectList();
    return Row(
      children: [
        SizedBox(
          width: _listWidth,
          child: StintPane.list(
            child: barred(
              columnBar(title: w.place(Place.projects)),
              _projectList(wide: true),
            ),
          ),
        ),
        Expanded(
          child: StintPane.detail(
            child: barred(
              columnBar(
                title: open ? c.projectName(id) : null,
                trailing: [commandsKey()],
              ),
              page,
            ),
          ),
        ),
      ],
    );
  }

  /// The place's two views, as a segmented control under the bar.
  Widget _projectTabs() => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 4),
    child: SizedBox(
      width: double.infinity,
      child: CupertinoSlidingSegmentedControl<ProjectView>(
        key: projectTabs,
        groupValue: c.projectView,
        onValueChanged: (view) {
          if (view != null) c.showProjects(view);
        },
        children: {
          ProjectView.projects: Text(w.projects),
          ProjectView.team: Text(w.team),
        },
      ),
    ),
  );

  /// A section's name, said as a heading.
  Widget _header(String text) =>
      Semantics(header: true, container: true, child: Text(text));

  /// Whether text is set at an accessibility size, where iOS stacks a row's
  /// value under its label.
  bool get _stacked => MediaQuery.textScalerOf(context).scale(17) > 17 * 1.3;

  /// A label with its value: on one line, the value at the end; at large
  /// text, the value under it.
  _RowTile _valueRow(String label, String value, {VoidCallback? onTap}) =>
      _stacked
      ? _RowTile(title: Text(label), subtitle: Text(value), onTap: onTap)
      : _RowTile(title: Text(label), additionalInfo: Text(value), onTap: onTap);

  /// The projects in a section for each client. Cupertino has no tree: the
  /// client names the section, as a grouped list does.
  Widget _projectList({bool wide = false}) => ListView(
    padding: const EdgeInsets.only(bottom: 12),
    children: [
      _projectTabs(),
      for (final client in c.clientsWithWork)
        CupertinoListSection.insetGrouped(
          header: _header(c.clientName(client.id)),
          separatorColor: const Color(0x00000000),
          children: _ruledRows([
            for (final plan in c.projectsFor(client.id))
              _RowTile(
                title: Text(c.projectName(plan.project)),
                subtitle: Text(
                  w.metaLine([
                    w.stageName(plan.stage),
                    w.usedOfBudget(c.minutesOn(plan.project), plan.budget),
                  ]),
                ),
                trailing: wide ? null : const CupertinoListTileChevron(),
                selected: wide && plan.project == c.openedProject,
                onTap: () => c.openProject(plan.project),
              ),
          ]),
        ),
    ],
  );

  /// A project's page: its stage, its budget against the hours used, its
  /// dates, its people and its tasks, in grouped sections.
  Widget _projectPage(String id) => ListenableBuilder(
    listenable: budget,
    builder: (context, _) {
      final plan = c.planOf(id), used = c.minutesOn(id);
      final next = plan.stage.next;
      final over = used > plan.budget;
      final accent = CupertinoTheme.of(context).primaryColor;
      final alert = CupertinoColors.systemRed.resolveFrom(context);
      // Each end on the date wheel; an end set past the other moves it too.
      Future<void> pickDate(bool first) async {
        final picked = await _pick(context, w, first ? plan.start : plan.end);
        if (picked == null || !mounted) return;
        var start = plan.start, end = plan.end;
        if (first) {
          start = picked;
          if (end.isBefore(start)) end = start;
        } else {
          end = picked;
          if (end.isBefore(start)) start = end;
        }
        c.setDates(id, start, end);
      }

      Widget budgetField(TextAlign align) => CupertinoTextField.borderless(
        controller: budget.showing(id),
        keyboardType: TextInputType.number,
        textAlign: align,
        onChanged: budget.changed,
        padding: const EdgeInsetsDirectional.fromSTEB(0, 7, 6, 7),
        suffix: Padding(
          padding: const EdgeInsetsDirectional.only(end: 14),
          child: Text(
            w.hoursUnit,
            style: TextStyle(color: _secondaryInk(context)),
          ),
        ),
      );

      return ListView(
        key: PageStorageKey('project-$id'),
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Align(
            alignment: AlignmentDirectional.topStart,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CupertinoListSection.insetGrouped(
                    header: _header(c.clientName(plan.client)),
                    children: [
                      _valueRow(w.stage, w.stageName(plan.stage)),
                      if (next != null)
                        _RowTile(
                          title: Text(
                            w.moveTo(next),
                            style: TextStyle(color: accent),
                          ),
                          onTap: () => c.advanceStage(id),
                        ),
                    ],
                  ),
                  CupertinoListSection.insetGrouped(
                    children: [
                      // The field takes its name from the row, as a
                      // Settings form row's field does; at large text the
                      // field stands under its name.
                      MergeSemantics(
                        child: _stacked
                            ? Padding(
                                padding: const EdgeInsetsDirectional.fromSTEB(
                                  20,
                                  10,
                                  14,
                                  6,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(w.budget),
                                    budgetField(TextAlign.start),
                                    if (budget.error case final error?)
                                      Text(
                                        error,
                                        style: TextStyle(color: alert),
                                      ),
                                  ],
                                ),
                              )
                            : CupertinoFormRow(
                                prefix: Text(w.budget),
                                error: budget.error == null
                                    ? null
                                    : Text(budget.error!),
                                child: budgetField(TextAlign.end),
                              ),
                      ),
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          20,
                          10,
                          14,
                          12,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 8,
                          children: [
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              spacing: 12,
                              children: [
                                Text(w.hoursUsed),
                                Text(
                                  w.usedOfBudget(used, plan.budget),
                                  style: TextStyle(
                                    color: over
                                        ? alert
                                        : _secondaryInk(context),
                                  ),
                                ),
                              ],
                            ),
                            ExcludeSemantics(
                              child: CupertinoLinearActivityIndicator(
                                progress: math.min(1, used / plan.budget),
                                color: over ? alert : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  CupertinoListSection.insetGrouped(
                    header: _header(w.dates),
                    children: [
                      _valueRow(
                        w.startDate,
                        w.dueDate(plan.start),
                        onTap: () => pickDate(true),
                      ),
                      _valueRow(
                        w.endDate,
                        w.dueDate(plan.end),
                        onTap: () => pickDate(false),
                      ),
                    ],
                  ),
                  CupertinoListSection.insetGrouped(
                    header: _header(w.team),
                    children: [
                      for (final (i, person) in plan.members.indexed)
                        _RowTile(
                          title: Text(c.personName(person)),
                          subtitle: Text(
                            i == 0
                                ? w.metaLine([c.roleOf(person), w.lead])
                                : c.roleOf(person),
                          ),
                        ),
                    ],
                  ),
                  CupertinoListSection.insetGrouped(
                    header: _header(w.tasks),
                    children: [
                      _RowTile(title: Text(w.openTaskCount(c.openTasksIn(id)))),
                      _RowTile(
                        title: Text(
                          w.showTasks,
                          style: TextStyle(color: accent),
                        ),
                        onTap: () => c.showProjectTasks(id),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    },
  );

  /// The team: each teammate's role, their week and what they are on now.
  /// On a wide window the control stands as it does over the list, so it stays
  /// under the pointer that pressed it.
  Widget _teamPage(bool wide) => Align(
    alignment: AlignmentDirectional.topStart,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: wide ? 760 : double.infinity),
      child: ListView(
        padding: const EdgeInsets.only(bottom: 12),
        children: [
          Align(
            alignment: AlignmentDirectional.topStart,
            child: SizedBox(
              width: wide ? _listWidth : null,
              child: _projectTabs(),
            ),
          ),
          CupertinoListSection.insetGrouped(
            children: [
              for (final person in team)
                _RowTile(
                  title: Text(c.personName(person.id)),
                  subtitle: Text(
                    '${w.metaLine([c.roleOf(person.id), w.weekHours(c.weekMinutesOf(person.id))])}\n'
                    '${switch (c.currentTask(person.id)) {
                      final task? => w.nowOn(w.text(task.title)),
                      null => w.noTimerRunning,
                    }}',
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}
