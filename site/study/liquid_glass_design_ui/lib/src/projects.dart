part of '../stint_liquid_glass_design.dart';

/// The budget's band behind the hours in a project's chart: the system's grey fill (120, 120, 128 at 20 % by day, 36 % by night), so the hours
/// in the accent stand on it and the band's top is the budget.
const _budgetBand = _Pair(Color(0x33787880), Color(0x5C787880));

/// How wide the list of a [GlassSplitPage] is.
const _listWide = 340.0;

extension _Projects on _Desk {
  /// Whether Projects stands in three columns, as an iPad's split view with a list does: the tabs' sidebar, the projects under their clients,
  /// and the open project. From 1,024 points wide, where the tabs are a sidebar; the team is one page.
  bool projectColumns(BuildContext context) => c.place == Place.projects && c.projectView == ProjectView.projects && _tabsFor(context) == _Tabs.sidebar;

  /// The project open, where it has a plan.
  String? get openPlan {
    final id = c.openedProject;
    return id != null && c.data.plans[id] != null ? id : null;
  }

  /// Whether a project's page is pushed over the list, as on a phone and an upright iPad: the tabs go while it shows.
  bool projectPushed(BuildContext context) => c.place == Place.projects && c.projectView == ProjectView.projects && openPlan != null && _tabsFor(context) != _Tabs.sidebar;

  /// Projects: the list, or the team; on a phone and an upright iPad an open project pushed over them. The bar and the control between the two
  /// views stand over both and stay as one fades into the other, so that its pill slides and it keeps the finger, the lens and the keyboard.
  Widget projectsPlace() {
    if (projectPushed(context)) return _project(openPlan!);
    return Builder(
      builder: (context) {
        final mac = _mac(context), columns = projectColumns(context), media = MediaQuery.of(context), rtl = Directionality.of(context) == TextDirection.rtl;
        return FocusTraversalGroup(
          policy: OrderedTraversalPolicy(),
          child: Stack(
            children: [
              Positioned.fill(
                child: FocusTraversalOrder(
                  order: const NumericFocusOrder(1),
                  child: FocusTraversalGroup(
                    child: _fade(c.projectView, switch (c.projectView) {
                      ProjectView.team => mac ? macTeam() : _team(),
                      ProjectView.projects => columns ? projectBesideList() : projectList(),
                    }),
                  ),
                ),
              ),
              // As wide as the list where that stands beside a page.
              PositionedDirectional(
                start: 0,
                end: columns ? null : 0,
                width: columns ? _edgeOf(context) + _listWide : null,
                top: 0,
                bottom: 0,
                child: FocusTraversalOrder(
                  order: const NumericFocusOrder(0),
                  child: FocusTraversalGroup(
                    child: MediaQuery(
                      data: !columns ? media : media.copyWith(padding: rtl ? media.padding.copyWith(left: 0) : media.padding.copyWith(right: 0)),
                      // Built once the view under it is laid out, which starts scrolled as the one before it was.
                      child: LayoutBuilder(builder: (context, _) => mac ? macProjectsBar(_edgeOf(context)) : _projectsBar(column: columns)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// The bar over Projects' two views with the place's name, and under it the control that changes them, which goes with the page. Beside the
  /// tabs' sidebar the control is in the middle of the list, and stays there over the team.
  Widget _projectsBar({required bool column}) {
    final scroll = projectsScroll;
    return page(
      scroll: scroll,
      title: w.place(Place.projects),
      column: column,
      body: (room) => Align(
        alignment: AlignmentDirectional.topStart,
        child: c.state != DataState.ready
            ? null
            // The room over it is in what rides: a finger finds it only within its own box, wherever that has gone.
            : _Riding(
                scroll: scroll,
                clear: GlassNavigationBar.largeHeightOf(context),
                child: Padding(
                  padding: room.copyWith(bottom: 0),
                  child: SizedBox(
                    width: _tabsFor(context) == _Tabs.sidebar ? _listWide : double.infinity,
                    child: _Measured(
                      onSize: (size) {
                        if (mounted && size.height != projectViewsHigh) redraw(() => projectViewsHigh = size.height);
                      },
                      child: Padding(
                        padding: _sides(context).copyWith(bottom: 16),
                        child: Center(heightFactor: 1, child: _projectViews()),
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _projectViews() =>
      GlassSegmentedControl<ProjectView>(value: c.projectView, onChanged: c.showProjects, children: {ProjectView.projects: Text(w.projects), ProjectView.team: Text(w.team)});

  /// Projects in columns ([projectColumns]): the list, and beside it the open project, or a word to choose one.
  Widget projectBesideList() {
    final id = openPlan;
    if (_mac(context)) return GlassSplitPage(content: macProjectList(), detail: _fade(id, id == null ? macNoProject() : macProject(id)));
    return GlassSplitPage(
      content: projectList(column: true),
      // On a ground of its own as the list is, so that both cover the page before at one pace.
      detail: ColoredBox(color: _groundOf(context), child: _fade(id, id == null ? _chooseProject() : _project(id))),
    );
  }

  /// The projects: under each client's name in its own section, or, as the middle column ([column]), as an outline that folds by client.
  Widget projectList({bool column = false}) {
    final scroll = scrolls[Place.projects]!;
    return page(
      scroll: scroll,
      title: w.place(Place.projects),
      column: column,
      bar: false,
      body: (room) => data(
        () => _Scroll(
          controller: scroll,
          padding: room,
          children: [
            SizedBox(height: projectViewsHigh),
            if (column)
              _outline()
            else
              for (final client in c.clientsWithWork)
                GlassListSection(
                  header: Text(c.clientName(client.id)),
                  children: [for (final plan in c.projectsFor(client.id)) _projectRow(plan, onTap: () => c.openProject(plan.project))],
                ),
          ],
        ),
      ),
    );
  }

  /// A project in the list: its name, its stage and its hours against its budget.
  Widget _projectRow(ProjectPlan plan, {bool chosen = false, required VoidCallback onTap}) => GlassListRow(
    key: ValueKey('project-${plan.project}'),
    title: Text(c.projectName(plan.project)),
    subtitle: Text(w.metaLine([w.stageName(plan.stage), w.usedOfBudget(c.minutesOn(plan.project), plan.budget)])),
    accessory: projectColumns(context) ? GlassRowAccessory.none : GlassRowAccessory.chevron,
    selected: chosen,
    onTap: onTap,
  );

  /// The projects under their clients as an outline, as an iPad folds the list of its middle column: each client a row that opens and closes, its projects
  /// under it, the open one marked. The workspace's tree keeps which are open and which is chosen.
  Widget _outline() => ListenableBuilder(
    listenable: projectTree.controller,
    builder: (context, _) {
      final tree = projectTree.controller;
      return GlassListSection.column(
        children: [
          for (final client in tree.roots)
            GlassDisclosure(
              key: ValueKey('client-$client'),
              controller: _clientFold(client, tree.isExpanded(client)),
              initiallyExpanded: tree.isExpanded(client),
              onExpansionChanged: (open) => open ? tree.expand(client) : tree.collapse(client),
              title: Text(projectTree.labelOf(client)),
              children: [
                for (final project in tree.childrenOf(client)) _projectRow(c.planOf(project), chosen: tree.isSelected(project), onTap: () => projectTree.activate(project)),
              ],
            ),
        ],
      );
    },
  );

  /// A client's fold, in step with the tree: open at once where the tree has it open as it first shows.
  ExpansibleController _clientFold(String client, bool open) {
    final fold = clientFolds.putIfAbsent(client, () => open ? (ExpansibleController()..expand()) : ExpansibleController());
    if (fold.isExpanded != open) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || fold.isExpanded == open) return;
        open ? fold.expand() : fold.collapse();
      });
    }
    return fold;
  }

  /// The page beside the list while no project is open.
  Widget _chooseProject() => page(
    scroll: projectScroll,
    title: '',
    large: false,
    foot: false,
    body: (room) => Padding(
      padding: room,
      child: Center(
        child: GlassEmptyState(icon: const Icon(CupertinoIcons.folder), title: Text(w.chooseProject), description: Text(w.chooseProjectHelp)),
      ),
    ),
  );

  /// A project's page, as a form: where it stands and the key that moves it on; its budget, the hours used and its dates; its hours week by
  /// week against the budget; the people on it; its open tasks.
  Widget _project(String id) => page(
    scroll: ownOf(id).scroll,
    title: c.projectName(id),
    large: false,
    foot: false,
    leading: [
      if (projectPushed(context)) ...[
        if (sidebarKey(context)) sidebarButton(),
        GlassButtonGroup(
          items: [GlassBarItem.back(onPressed: () => c.openProject(null), semanticLabel: w.back)],
        ),
      ],
    ],
    body: (room) => ListenableBuilder(
      listenable: ownOf(id).budget,
      builder: (context, _) => _Scroll(controller: ownOf(id).scroll, padding: room, children: _projectParts(id)),
    ),
  );

  List<Widget> _projectParts(String id) {
    final plan = c.planOf(id), used = c.minutesOn(id), next = plan.stage.next;
    final over = used > plan.budget, red = _Ink.red.at(context), muted = _Ink.secondary.at(context);
    final lead = plan.members.first;
    return [
      GlassListSection(
        header: Text(c.clientName(plan.client)),
        children: [
          GlassListRow(title: Text(w.stage), additionalInfo: Text(w.stageName(plan.stage))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: GlassStepProgress(steps: [for (final stage in ProjectStage.values) w.stageName(stage)], index: plan.stage.index),
          ),
          if (next != null) GlassListRow(title: Text(w.moveTo(next)), role: GlassRowRole.action, onTap: () => c.advanceStage(id)),
        ],
      ),
      // The budget as a form's number: typed in whole hours at the row's end, the unit after it; the hours used against it, a meter under
      // them; and the dates, whose row opens a calendar of the stretch.
      GlassListSection(
        footer: switch (ownOf(id).budget.error) {
          final error? => Semantics(
            liveRegion: true,
            child: Text(error, style: TextStyle(color: red)),
          ),
          null => null,
        },
        children: [
          GestureDetector(behavior: HitTestBehavior.opaque, excludeFromSemantics: true, onTap: ownOf(id).budgetFocus.requestFocus, child: _Field(w.budget, _budgetField(id))),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 11, 20, 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 9,
              children: [
                MergeSemantics(
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 12,
                    children: [
                      Text(w.hoursUsed),
                      Text(w.usedOfBudget(used, plan.budget), style: TextStyle(color: over ? red : muted)),
                    ],
                  ),
                ),
                ExcludeSemantics(child: GlassMeter(value: math.min(1, used / math.max(1, plan.budget)), criticalValue: 1)),
              ],
            ),
          ),
          _datesRow(id, plan),
        ],
      ),
      _Heading(w.hoursToDate),
      _Card(
        child: SizedBox(height: 200, child: LayoutBuilder(builder: (context, box) => _hoursChart(id, box.maxWidth))),
      ),
      const SizedBox(height: 30),
      // The people on it together, its lead named; a tap shows the team's work, task and week.
      GlassListSection(
        header: Text(w.team),
        children: [
          GlassListRow(
            leading: GlassAvatarGroup(size: 32, semanticLabel: c.peopleOn(id).join(', '), children: [for (final person in plan.members) _avatar(person, 32)]),
            title: Text(c.peopleOn(id).join(', ')),
            subtitle: Text(w.metaLine([w.lead, c.personName(lead)])),
            accessory: GlassRowAccessory.chevron,
            onTap: () => c.showProjects(ProjectView.team),
          ),
        ],
      ),
      GlassListSection(
        header: Text(w.tasks),
        children: [
          GlassListRow(title: Text(w.openTaskCount(c.openTasksIn(id)))),
          GlassListRow(title: Text(w.showTasks), role: GlassRowRole.action, onTap: () => c.showProjectTasks(id)),
        ],
      ),
    ];
  }

  /// A teammate's initials on a disc.
  Widget _avatar(String person, double size) =>
      GlassAvatar(key: ValueKey('person-$person'), size: size, initials: c.personName(person).split(' ').map((s) => s.characters.first).join());

  /// The hours to date week by week, on the budget's band. Each week is named under the plot where every name fits its share of the
  /// width; where they don't, as on a phone, x runs in days from the first week and is named only on the chart's own ticks, so no name is
  /// cut short.
  Widget _hoursChart(String id, double width) {
    final plan = c.planOf(id), used = c.minutesOn(id), chart = c.chartOf(id), weeks = chart.labels.length;
    // The axis's words: 11 points beside a body of 17, and about three quarters of the body as the text grows past it.
    final body = MediaQuery.textScalerOf(context).scale(17);
    final style = DefaultTextStyle.of(context).style.merge(TextStyle(fontSize: body <= 17 ? body * 11 / 17 : math.max(11, .76 * body)));
    var widest = 0.0;
    for (final label in chart.labels) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: style),
        textDirection: Directionality.of(context),
      )..layout();
      widest = math.max(widest, painter.width);
      painter.dispose();
    }
    // The values' labels take about 36 points at the plot's end; each name wants 4 more than its width.
    final named = weeks == 0 || (width - 36) / weeks >= widest + 4;
    final first = mondayOf(plan.start), days = named ? null : [for (var i = 0; i < weeks; i++) 7.0 * i];
    return GlassLineChart(
      semanticLabel: w.hoursChartSummary(used, plan.budget, chart.hours.length),
      categories: named ? chart.labels : null,
      formatX: named ? null : (x) => w.weekOf(addDays(first, x.round())),
      showArea: true,
      // The budget first, so the hours lie on its band.
      series: [
        GlassChartSeries(label: w.budget, values: chart.budget, x: days, color: _budgetBand.at(context)),
        GlassChartSeries(label: w.hoursToDate, values: chart.hours, x: days, color: _Ink.accent(context)),
      ],
      valueFormat: RawChartValueFormat.custom((v, _, _) => w.wholeHours((v * 60).round())),
    );
  }

  /// The budget's field, as wide as its figure, so the figure stands against the unit after it whatever its digits. A plain field keeps 20
  /// points beside its words and 52 of height, for a row of its own, 12 and 32 on a desktop; in this row they lie outside the figure's box,
  /// as the row has its own.
  Widget _budgetField(String id) {
    final (budget: field, :budgetFocus, scroll: _) = ownOf(id);
    final desk = _mac(context);
    final style = DefaultTextStyle.of(context).style.merge(TextStyle(fontSize: desk ? 13 : 17));
    final painter = TextPainter(textDirection: Directionality.of(context), textScaler: MediaQuery.textScalerOf(context));
    double measure(String text) {
      painter
        ..text = TextSpan(text: text, style: style)
        ..layout();
      return painter.width;
    }

    // A Mac's ring lies round the unit too, which stands 8 after the field's words.
    final unit = ExcludeSemantics(
      child: Text(w.hoursUnit, style: TextStyle(color: _Ink.secondary.at(context))),
    );
    final wide = measure(field.text.isEmpty ? '0' : field.text) + (desk ? 10 + measure(w.hoursUnit) : 6), high = painter.height;
    painter.dispose();
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        SizedBox(
          width: wide,
          height: high,
          child: OverflowBox(
            maxWidth: wide + 2 * (desk ? 12 : 20),
            maxHeight: double.infinity,
            child: GlassTextField(
              controller: field,
              focusNode: budgetFocus,
              fieldStyle: GlassTextFieldStyle.plain,
              keyboardType: TextInputType.number,
              semanticLabel: w.budgetInHours,
              onChanged: field.changed,
              trailing: desk ? unit : null,
            ),
          ),
        ),
        if (!desk) unit,
      ],
    );
  }

  /// The dates' row: the stretch in words, and a tap that opens its calendar, over the page on a wide window and on a sheet on a phone.
  Widget _datesRow(String id, ProjectPlan plan) {
    final row = GlassListRow(
      title: Text(w.dates),
      additionalInfo: Text(w.dateRange(plan.start, plan.end)),
      onTap: () => redraw(() {
        datesPicked = RawDateRange(plan.start, plan.end);
        datesOpen = true;
      }),
    );
    if (MediaQuery.sizeOf(context).shortestSide < 600) return row;
    return GlassPopover(
      open: datesOpen,
      onOpenChanged: (open) {
        if (!open) redraw(() => datesOpen = false);
      },
      semanticLabel: w.dates,
      content: (context) => SizedBox(
        width: 340,
        child: Padding(padding: const EdgeInsets.all(12), child: _rangeCalendar(id, live: true)),
      ),
      child: row,
    );
  }

  /// The calendar of a project's stretch: a first tap starts it, a second ends it. [live] sets the dates as the second tap comes, as a
  /// popover does; else Done sets them.
  Widget _rangeCalendar(String id, {bool live = false}) => StatefulBuilder(
    builder: (context, setRange) => GlassCalendar.range(
      range: datesPicked,
      firstDate: DateTime(2026),
      lastDate: DateTime(2028, 12, 31),
      currentDate: studyToday,
      onRangeChanged: (range) {
        setRange(() => datesPicked = range);
        if (live && range.end != null) c.setDates(id, range.start, range.end!);
      },
    ),
  );

  /// A phone's sheet of the open project's dates.
  Widget datesSheet(Widget child) {
    final id = openPlan;
    return GlassSheet(
      open: datesOpen && id != null && MediaQuery.sizeOf(context).shortestSide < 600,
      onOpenChanged: (open) {
        if (!open) redraw(() => datesOpen = false);
      },
      heights: const [.62, 1],
      grouped: true,
      semanticLabel: w.dates,
      content: (context) {
        if (id == null) return const SizedBox.shrink();
        return StatefulBuilder(
          builder: (context, setSheet) {
            final range = datesPicked;
            void done() {
              if (range?.end case final end?) c.setDates(id, range!.start, end);
              redraw(() => datesOpen = false);
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _sheetBar(
                  w.dates,
                  leading: barButton(w.cancel, CupertinoIcons.xmark, () => redraw(() => datesOpen = false)),
                  trailing: GlassButtonGroup(
                    tint: _Ink.accent(context),
                    items: [GlassBarItem(icon: const Icon(CupertinoIcons.checkmark), semanticLabel: w.apply, onPressed: range?.end == null ? null : done)],
                  ),
                ),
                Expanded(
                  child: _Scroll(
                    padding: _sides(context).copyWith(top: 6, bottom: 30),
                    children: [
                      GlassCalendar.range(
                        range: range,
                        firstDate: DateTime(2026),
                        lastDate: DateTime(2028, 12, 31),
                        currentDate: studyToday,
                        onRangeChanged: (picked) => setSheet(() => datesPicked = picked),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
      child: child,
    );
  }

  /// The team: each teammate's role and week, and what they are on now.
  Widget _team() {
    return page(
      scroll: teamScroll,
      title: w.place(Place.projects),
      bar: false,
      body: (room) => data(
        () => _Scroll(
          controller: teamScroll,
          padding: room,
          children: [
            SizedBox(height: projectViewsHigh),
            GlassListSection(
              children: [
                for (final person in team)
                  GlassListRow(
                    leading: _avatar(person.id, 40),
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
}
