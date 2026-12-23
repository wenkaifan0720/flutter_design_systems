part of '../stint_material.dart';

/// The list of projects beside the open one.
const double _listWidth = 355;

extension _Projects on _Desk {
  /// Projects: the projects by client and, on a wide window, the one open
  /// beside them; or the team.
  Widget workspaceProjects(bool wide) {
    if (c.projectView == ProjectView.team) return _teamPage(wide);
    final id = c.openedProject;
    final page = id == null || c.data.plans[id] == null
        ? Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                w.chooseProject,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          )
        : _projectPage(id, titled: wide);
    if (!wide) return id == null ? _projectList() : page;
    return Row(
      children: [
        SizedBox(
          width: _listWidth,
          child: StintPane.list(child: _projectList(wide: true)),
        ),
        const VerticalDivider(width: 1),
        Expanded(child: StintPane.detail(child: page)),
      ],
    );
  }

  /// The place's two views, as Material's primary tabs.
  Widget _projectTabs() => DefaultTabController(
    key: projectTabs,
    length: 2,
    initialIndex: c.projectView.index,
    child: TabBar(
      onTap: (i) => c.showProjects(ProjectView.values[i]),
      tabs: [
        Tab(text: w.projects),
        Tab(text: w.team),
      ],
    ),
  );

  /// The projects under their clients. Material has no tree: each client's
  /// projects stand under its name, as a list's subheader.
  Widget _projectList({bool wide = false}) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.only(bottom: 12),
      children: [
        _projectTabs(),
        for (final client in c.clientsWithWork) ...[
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 20, 16, 4),
            child: Semantics(
              header: true,
              container: true,
              child: Text(
                c.clientName(client.id),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ),
          for (final plan in c.projectsFor(client.id))
            ListTile(
              title: Text(c.projectName(plan.project)),
              subtitle: Text(
                w.metaLine([
                  w.stageName(plan.stage),
                  w.usedOfBudget(c.minutesOn(plan.project), plan.budget),
                ]),
              ),
              trailing: _people(plan, most: 3),
              selected: wide && plan.project == c.openedProject,
              onTap: () => c.openProject(plan.project),
            ),
        ],
      ],
    );
  }

  /// [person]'s initial, as the edition's other avatars show a teammate.
  Widget _avatar(String person, {double radius = 14}) {
    final name = c.personName(person);
    return CircleAvatar(
      radius: radius,
      child: Text(
        name.characters.first,
        style: TextStyle(fontSize: radius * 0.9),
      ),
    );
  }

  /// The people on [plan], the lead first; Material has no group of
  /// avatars, so they stand side by side, each named by a tooltip.
  Widget _people(ProjectPlan plan, {int most = 4}) {
    final shown = plan.members.take(most).toList();
    final rest = plan.members.length - shown.length;
    return Semantics(
      label: w.peopleOn(c.peopleOn(plan.project)),
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            for (final person in shown)
              Tooltip(message: c.personName(person), child: _avatar(person)),
            if (rest > 0)
              Text(
                '\u2068+${w.number(rest)}\u2069',
                style: Theme.of(context).textTheme.labelMedium,
              ),
          ],
        ),
      ),
    );
  }

  /// A project's page: its client and stage, its budget against the hours
  /// used, its dates, its people and its tasks. [titled]: beside the list,
  /// where no bar names it.
  Widget _projectPage(String id, {required bool titled}) => ListenableBuilder(
    listenable: budget,
    builder: (context, _) {
      final plan = c.planOf(id), used = c.minutesOn(id);
      final theme = Theme.of(context);
      final type = theme.textTheme, scheme = theme.colorScheme;
      final next = plan.stage.next;
      final over = used > plan.budget;
      Future<void> pickDates() async {
        final range = await showDateRangePicker(
          context: context,
          firstDate: DateTime(2026),
          lastDate: DateTime(2027, 12, 31),
          currentDate: studyToday,
          initialDateRange: DateTimeRange(start: plan.start, end: plan.end),
          saveText: w.apply,
          cancelText: w.cancel,
        );
        if (range != null) c.setDates(id, range.start, range.end);
      }

      Widget section(String title, List<Widget> children) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Semantics(header: true, child: Text(title, style: type.titleMedium)),
          ...children,
        ],
      );
      final wide = MediaQuery.sizeOf(context).width >= 600;
      final budgetField = TextField(
        controller: budget.showing(id),
        keyboardType: TextInputType.number,
        onChanged: budget.changed,
        decoration: InputDecoration(
          labelText: w.budget,
          suffixText: w.hoursUnit,
          errorText: budget.error,
          border: const OutlineInputBorder(),
        ),
      );
      final meter = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          // The name at the start and the figure at the end, each
          // as wide as its words.
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: 12,
            children: [
              Flexible(child: Text(w.hoursUsed, style: type.labelLarge)),
              Flexible(
                child: Text(
                  w.usedOfBudget(used, plan.budget),
                  textAlign: TextAlign.end,
                  style: type.bodyMedium?.copyWith(
                    color: over ? scheme.error : null,
                  ),
                ),
              ),
            ],
          ),
          ExcludeSemantics(
            child: LinearProgressIndicator(
              value: math.min(1, used / plan.budget),
              color: over ? scheme.error : null,
            ),
          ),
        ],
      );
      // Material's date field: the range as an outlined field's
      // value, its calendar key opening the range picker.
      final dates = Semantics(
        button: true,
        label: w.dates,
        value: w.dateRange(plan.start, plan.end),
        excludeSemantics: true,
        child: InkWell(
          onTap: pickDates,
          borderRadius: BorderRadius.circular(4),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: w.dates,
              border: const OutlineInputBorder(),
              suffixIcon: const Icon(Icons.date_range),
            ),
            // The value in a text field's type, so the field stands as
            // tall as Budget beside it.
            child: Text(
              w.dateRange(plan.start, plan.end),
              style: type.bodyLarge,
            ),
          ),
        ),
      );
      return ListView(
        key: PageStorageKey('project-$id'),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Align(
            alignment: AlignmentDirectional.topStart,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 24,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [
                      if (titled) heading(c.projectName(id)),
                      Row(
                        spacing: 12,
                        children: [
                          Expanded(
                            child: Text(
                              c.clientName(plan.client),
                              style: type.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          _people(plan),
                        ],
                      ),
                    ],
                  ),
                  // Material's stepper, read only: the stages, those done
                  // ticked, the one under way lit. Its steps take no tap, a
                  // key or a screen reader's press: the stage moves on with
                  // the button under it.
                  IgnorePointer(
                    child: ExcludeFocus(
                      child: Stepper(
                        physics: const NeverScrollableScrollPhysics(),
                        margin: EdgeInsets.zero,
                        currentStep: plan.stage.index,
                        controlsBuilder: (_, _) => const SizedBox.shrink(),
                        steps: [
                          for (final stage in ProjectStage.values)
                            Step(
                              title: Text(w.stageName(stage)),
                              // As wide as the stepper, so the line on from
                              // the stage under way stays under its mark.
                              content: const SizedBox(width: double.infinity),
                              isActive: stage.index <= plan.stage.index,
                              state: stage.index < plan.stage.index
                                  ? StepState.complete
                                  : StepState.indexed,
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (next != null)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FilledButton.tonalIcon(
                        icon: const Icon(Icons.arrow_forward),
                        onPressed: () => c.advanceStage(id),
                        label: Text(w.moveTo(next)),
                      ),
                    ),
                  // Budget and Dates side by side on a wide window, level,
                  // and the hours used under them across the whole width;
                  // on a phone the same order, one under another.
                  if (wide)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 24,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 16,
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
                      spacing: 24,
                      children: [budgetField, dates, meter],
                    ),
                  // The people, each a list row with their role: Material's
                  // chips are controls, and these only show.
                  section(w.team, [
                    Column(
                      children: [
                        for (final (i, person) in plan.members.indexed)
                          ListTile(
                            key: ValueKey('person-$person'),
                            contentPadding: EdgeInsets.zero,
                            leading: _avatar(person),
                            title: Text(c.personName(person)),
                            subtitle: Text(
                              i == 0
                                  ? w.metaLine([c.roleOf(person), w.lead])
                                  : c.roleOf(person),
                            ),
                          ),
                      ],
                    ),
                  ]),
                  section(w.tasks, [
                    Text(
                      w.openTaskCount(c.openTasksIn(id)),
                      style: type.bodyLarge,
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.checklist),
                        onPressed: () => c.showProjectTasks(id),
                        label: Text(w.showTasks),
                      ),
                    ),
                  ]),
                ],
              ),
            ),
          ),
        ],
      );
    },
  );

  /// The team: each teammate's role, what they are on now and their week.
  /// On a wide window the tabs stand as they do over the list, so they stay
  /// under the pointer that pressed them.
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
          const SizedBox(height: 8),
          for (final person in team)
            ListTile(
              leading: _avatar(person.id, radius: 20),
              title: Text(c.personName(person.id)),
              isThreeLine: true,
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
    ),
  );
}
