part of '../stint_civic.dart';

enum _Action { status, move, delete }

extension _TasksService on _ServiceState {
  /// The records, in the frame the masthead's words stand in, as Today's page
  /// is: the masthead and the body share one width.
  Widget taskService() => Padding(
    padding: EdgeInsetsDirectional.only(end: _frameEnd),
    child: _records(),
  );

  Widget _records() => NavigatorPopHandler<void>(
    onPopWithResult: (_) => records.currentState?.maybePop(),
    // The routes keep nodes of their own, as the app's navigator's do. Under
    // a container that merges, a route's node comes only when a list opens
    // over it, and on the web the field's input moves into it and loses the
    // focus the tap just gave it.
    child: Semantics(
      explicitChildNodes: true,
      child: Navigator(
        key: records,
        onGenerateRoute: (_) => CivicPageRoute<void>(
          builder: (_) => ListenableBuilder(
            listenable: c,
            builder: (ctx, _) => ColoredBox(
              color: ctx.civicTheme.scaffoldBackground,
              child: LayoutBuilder(
                builder: (_, panes) {
                  // Side by side, each pane has its own toaster: a notice
                  // stands in the pane it is about, never across the seam.
                  // A table takes the whole width, and a task opens over it.
                  final wide = !CivicLayout.isApp(MediaQuery.sizeOf(ctx).width);
                  final table = wide && c.taskLayout == TaskLayout.table;
                  final sideBySide =
                      !table && PaneNotices.sideBySideAt(panes.maxWidth);
                  return RawListDetail<String>(
                    selectedItem: c.draft?.task.id,
                    onSelectedItemChanged: (v) {
                      if (v == null) c.openTask(null);
                    },
                    // The page's margins take 80 of it: at 396 a row's title had
                    // about 250 and most wrapped beside a wider empty pane.
                    listWidth: 460,
                    sideBySide: wide && !table,
                    listBuilder: (_) => notices.list(
                      sideBySide: sideBySide,
                      child: taskList(wide: wide, table: table),
                    ),
                    // Beside an empty, unmatched or failed list there is nothing to open.
                    emptyDetailBuilder: (_) => Visibility(
                      visible: c.hasRowToOpen,
                      child: CivicPageBody(
                        title: Text(w.chooseTask),
                        children: [
                          CivicInset(child: Text(w.chooseTaskHelp)),
                          if (c.state == DataState.ready &&
                              c.data.tasks.isNotEmpty) ...[
                            const SizedBox(height: 32),
                            CivicSectionHeader(title: Text(w.byProject)),
                            CivicListGroup(
                              children: [
                                for (final p in projects)
                                  CivicListRow(
                                    title: Text(w.text(p.name)),
                                    subtitle: Text(
                                      '${w.openTasks}${w.dot}${w.number(c.openTasks.where((t) => t.project == p.id).length)}',
                                    ),
                                    onTap: () => c.filter((f) {
                                      f.projects = {p.id};
                                      f.status = TaskStatus.open;
                                    }),
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    detailBuilder: (_, id) => notices.detail(
                      sideBySide: sideBySide,
                      child: _TaskForm(
                        key: ValueKey(id),
                        service: this,
                        id: id,
                      ),
                    ),
                    detailRouteBuilder: (build) => CivicPageRoute<void>(
                      builder: (ctx) => ColoredBox(
                        color: ctx.civicTheme.scaffoldBackground,
                        child: build(ctx),
                      ),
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

  void reset() {
    search.clear();
    c.filter((f) => f.reset());
  }

  /// Opens a new task, once the open one may be left.
  Future<void> create() async {
    if (await canLeave() && mounted) c.newTask();
  }

  /// A table opens tasks over it: an open one closes first.
  Future<void> show(TaskLayout layout) async {
    if (layout == TaskLayout.table && c.draft != null) {
      if (!await canLeave() || !mounted) return;
      c.openTask(null);
    }
    c.showLayout(layout);
  }

  /// [wide]: a window that takes a table; [table]: the tasks show as one.
  /// New task is the page's one button, the rest links.
  Widget taskList({required bool wide, required bool table}) {
    final f = c.filters,
        results = c.visible,
        noMatches = f.active && c.data.tasks.isNotEmpty;
    return CivicPageBody(
      title: Text(w.tasks),
      // A table takes the page's full width, as a wide table's page does.
      maxWidth: table ? double.infinity : null,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: CivicButton(
            expand: false,
            icon: const Icon(LucideIcons.plus),
            onPressed: create,
            child: Text(w.newTask),
          ),
        ),
        const SizedBox(height: 12),
        CivicSearchField(
          key: const ValueKey('search-tasks'),
          controller: search,
          labelText: w.search,
          buttonLabel: w.search,
          onSubmitted: (v) => c.filter((f) => f.search = v),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            filtersKey(wide),
            CivicLink(
              onPressed: () => c.toggleSelection(),
              child: Text(c.selecting ? w.stopSelecting : w.select),
            ),
            icon(LucideIcons.refreshCw, w.refresh, c.refresh),
          ],
        ),
        if (f.count > 0)
          RawChipGroup(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (f.status != TaskStatus.all)
                CivicTag(
                  label: Text(w.statusName(f.status)),
                  tone: CivicTone.info,
                ),
              for (final id in f.projects)
                CivicTag(label: Text(c.projectName(id))),
              for (final id in f.assignees)
                CivicTag(label: Text(c.personName(id))),
              for (final label in f.labels)
                CivicTag(label: Text(w.labelName(label))),
            ],
          ),
        if (wide) ...[
          const SizedBox(height: 16),
          CivicSegmentedControl<TaskLayout>(
            labelText: w.view,
            segments: [
              for (final l in TaskLayout.values)
                CivicSegment(value: l, label: w.layoutName(l)),
            ],
            value: c.taskLayout,
            onChanged: show,
          ),
        ],
        const SizedBox(height: 20),
        if (c.selecting) ...[
          Wrap(
            spacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Semantics(
                liveRegion: true,
                child: Text(
                  w.selected(c.selected.length),
                  style: context.civicText.label,
                ),
              ),
              CivicLink(onPressed: c.selectResults, child: Text(w.selectAll)),
            ],
          ),
          const SizedBox(height: 8),
          // Off until a row is picked.
          CivicToolbar(
            semanticLabel: w.actions,
            children: [
              for (final (action, name, glyph) in _actions(c.selected))
                CivicButton.secondary(
                  icon: Icon(glyph),
                  isDestructiveAction: action == _Action.delete,
                  onPressed: c.selected.isEmpty
                      ? null
                      : () => act(c.selected, action),
                  child: Text(name),
                ),
            ],
          ),
          const SizedBox(height: 20),
        ],
        load(
          () => results.isEmpty
              ? CivicEmptyState(
                  title: Text(noMatches ? w.noMatches : w.noTasks),
                  actions: [
                    if (noMatches)
                      CivicLink(onPressed: reset, child: Text(w.reset)),
                  ],
                  children: [Text(noMatches ? w.searchHelp : w.allClear)],
                )
              : table
              ? taskTable(results.length)
              : Column(
                  key: const ValueKey('task-rows'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CivicListGroup(
                      title: Text(w.totalTasks(results.length)),
                      children: [for (final task in results) taskRow(task)],
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget taskRow(Task t) {
    final title = w.text(t.title),
        desc = '${c.projectName(t.project)}${w.dot}${w.shortDate(t.due)}';
    final selected = c.selecting
        ? c.selected.contains(t.id)
        : c.draft?.task.id == t.id;
    if (c.selecting) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: CivicCheckbox(
          value: selected,
          labelText: title,
          helperText: desc,
          onChanged: (_) => c.toggleSelection(t.id),
        ),
      );
    }
    return StintRow(
      // Its fill covers the group's rules above and under it.
      reach: const EdgeInsets.symmetric(vertical: 1),
      row: CivicListRow(
        title: Text(title),
        subtitle: Text(desc),
        showChevron: false,
        showRule: false,
        selected: selected,
        semanticLabel:
            '$title, ${c.projectName(t.project)}, ${w.shortDate(t.due)}',
        // The row's own padding, and at its end the menu key's 48.
        style: const CivicStyle(
          padding: WidgetStatePropertyAll(
            EdgeInsetsDirectional.fromSTEB(16, 17, 68, 17),
          ),
        ),
        onTap: () => record(t),
      ),
      control: Padding(
        padding: const EdgeInsetsDirectional.only(end: 4),
        child: actionMenu({t.id}, '${w.actions}${w.dot}${t.id}'),
      ),
    );
  }

  bool _allDone(Set<String> ids) =>
      ids.isNotEmpty &&
      c.data.tasks.where((t) => ids.contains(t.id)).every((t) => t.done);

  /// What can be done to these tasks, in a row's menu and on the picked rows'
  /// toolbar alike.
  List<(_Action, String, IconData)> _actions(Set<String> ids) => [
    (
      _Action.status,
      _allDone(ids) ? w.reopen : w.complete,
      LucideIcons.circleCheck,
    ),
    (_Action.move, w.move, LucideIcons.folderInput),
    (_Action.delete, w.delete, LucideIcons.trash2),
  ];

  // The task's lesser actions, in Civic's menu from its ⋯ key; each is also
  // on the task's own page.
  Widget actionMenu(Set<String> targets, String name) {
    final ids = Set.of(targets);
    return CivicMenu<_Action>(
      semanticLabel: name,
      align: RawPopoverAlign.end,
      items: [
        for (final (action, name, glyph) in _actions(ids))
          CivicMenuItem(
            value: action,
            label: name,
            icon: Icon(glyph),
            isDestructiveAction: action == _Action.delete,
            startsGroup: action == _Action.delete,
          ),
      ],
      onSelected: (action) => act(ids, action),
      builder: (ctx, anchor) => icon(LucideIcons.ellipsis, name, anchor.toggle),
    );
  }

  Future<void> act(Set<String> ids, _Action action) async {
    if (!mounted) return;
    if (ids.contains(c.draft?.task.id) && !await canLeave()) return;
    if (!mounted) return;
    switch (action) {
      case _Action.status:
        c.changeTasks(ids, done: !_allDone(ids));
      case _Action.move:
        final chosen = await showCivicDialog<String>(
          context: context,
          builder: (ctx) => CivicDialog(
            title: Text(w.move),
            actions: [
              CivicButton.secondary(
                onPressed: () => Navigator.pop(ctx),
                child: Text(w.cancel),
              ),
            ],
            content: CivicListGroup(
              children: [
                for (final p in projects)
                  CivicListRow(
                    title: Text(w.text(p.name)),
                    onTap: () => Navigator.pop(ctx, p.id),
                  ),
              ],
            ),
          ),
        );
        if (chosen != null && mounted) c.changeTasks(ids, project: chosen);
      case _Action.delete:
        final removed = c.deleteTasks(ids);
        CivicToast.show(
          notices.forList(context),
          w.deleted,
          actionLabel: w.undo,
          onActionPressed: () => c.undoDelete(removed),
        );
    }
  }

  /// The tasks as a table: a press on a heading sorts, a row opens its task
  /// (or, while selecting, picks it), and done tasks come a page at a time
  /// under it.
  Widget taskTable(int count) => ListenableBuilder(
    listenable: c.table,
    builder: (_, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        CivicTable<Task>(
          controller: c.table,
          caption: Text(w.totalTasks(count)),
          selectable: c.selecting,
          onActivate: record,
          cellBuilder: (_, t, column) => Text(c.table.text(t, column)),
        ),
        if (c.table.pageCount > 1)
          CivicPagination(
            pageCount: c.table.pageCount,
            selectedIndex: c.table.page,
            onPageChanged: c.table.goToPage,
          ),
      ],
    ),
  );

  /// Filters opens under its link on a wide window, beside the list it
  /// changes, and changes it as it goes; elsewhere a page or a dialog,
  /// changed on Apply.
  Widget filtersKey(bool wide) {
    final f = c.filters;
    Widget key(VoidCallback onPressed) => CivicLink(
      onPressed: onPressed,
      child: Text(
        f.count == 0 ? w.filters : '${w.filters} (${w.number(f.count)})',
      ),
    );
    if (!wide) return key(filters);
    return CivicPopover(
      title: Text(w.filters),
      semanticLabel: w.filters,
      width: 520,
      builder: (_, anchor) => key(anchor.toggle),
      content: ListenableBuilder(
        listenable: c,
        builder: (_, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            filterFields(c.filters, c.filter, live: true),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: CivicLink(onPressed: reset, child: Text(w.reset)),
            ),
          ],
        ),
      ),
    );
  }

  /// The fields of the filters [f]; [change] edits them, a page's copy or
  /// the list's own. People and labels each take several at once.
  Widget filterFields(
    TaskFilters f,
    void Function(void Function(TaskFilters) edit) change, {
    bool live = false,
  }) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      StintColumns(
        minWidth: 180,
        spacing: 16,
        children: [
          CivicSelect(
            labelText: w.status,
            value: f.status,
            items: [
              for (final s in TaskStatus.values)
                CivicSelectItem(value: s, label: w.statusName(s)),
            ],
            onChanged: (v) => change((f) => f.status = v),
          ),
          CivicSelect(
            labelText: w.sort,
            value: f.sort,
            items: [
              for (final s in TaskSort.values)
                CivicSelectItem(value: s, label: w.sortName(s)),
            ],
            onChanged: (v) => change((f) => f.sort = v),
          ),
        ],
      ),
      StintColumns(
        minWidth: 180,
        spacing: 16,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              CivicCheckboxGroup<String>(
                labelText: w.project,
                options: [for (final p in projects) p.id],
                labelOf: c.projectName,
                value: f.projects,
                onChanged: (v) => change((f) => f.projects = v),
              ),
              // In the panel the labels sit under the projects, so its two
              // columns run about as long and it fits under its key.
              if (live)
                CivicCheckboxGroup<Label>(
                  labelText: w.labels,
                  options: Label.values,
                  labelOf: w.labelName,
                  value: f.labels,
                  onChanged: (v) => change((f) => f.labels = v),
                ),
            ],
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              live
                  ? CivicCheckboxGroup<String>(
                      labelText: w.assignee,
                      options: [for (final p in team) p.id],
                      labelOf: c.personName,
                      value: f.assignees,
                      onChanged: (v) => change((f) => f.assignees = v),
                    )
                  : CivicMultiSelect<String>(
                      labelText: w.assignee,
                      hintText: w.anyone,
                      options: [for (final p in team) p.id],
                      displayStringForOption: c.personName,
                      values: [
                        for (final p in team)
                          if (f.assignees.contains(p.id)) p.id,
                      ],
                      onChanged: (v) => change((f) => f.assignees = v.toSet()),
                    ),
              if (!live)
                CivicMultiSelect<Label>(
                  labelText: w.labels,
                  hintText: w.anyLabel,
                  options: Label.values,
                  displayStringForOption: w.labelName,
                  values: [
                    for (final l in Label.values)
                      if (f.labels.contains(l)) l,
                  ],
                  onChanged: (v) => change((f) => f.labels = v.toSet()),
                ),
            ],
          ),
        ],
      ),
    ],
  );

  Future<void> filters() async {
    final draft = c.filters.copy();
    Widget form(StateSetter set) =>
        filterFields(draft, (edit) => set(() => edit(draft)));
    // On a phone the choices are a task of their own, a page as adding an
    // entry is, with Apply held at its foot; a dialog there would scroll its
    // buttons out of sight.
    final result = MediaQuery.sizeOf(context).width < CivicLayout.medium
        ? await Navigator.of(context, rootNavigator: true).push(
            CivicSheetPage<bool>(
              child: StatefulBuilder(
                builder: (ctx, set) => CivicScaffold(
                  topBar: const CivicTopBar(
                    title: Text('Stint'),
                    emblem: Icon(LucideIcons.clipboardList),
                  ),
                  body: CivicPageBody(
                    backLink: CivicBackLink(
                      label: Text(w.back),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                    title: Text(w.filters),
                    action: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 12,
                      children: [
                        CivicButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: Text(w.apply),
                        ),
                        Center(
                          child: CivicLink(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: Text(w.reset),
                          ),
                        ),
                      ],
                    ),
                    children: [form(set)],
                  ),
                ),
              ),
            ).createRoute(context),
          )
        : await showCivicDialog<bool>(
            context: context,
            builder: (ctx) => StatefulBuilder(
              builder: (ctx, set) => CivicDialog(
                title: Text(w.filters),
                content: form(set),
                actions: [
                  CivicButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: Text(w.apply),
                  ),
                  CivicButton.secondary(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(w.cancel),
                  ),
                  CivicLink(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: Text(w.reset),
                  ),
                ],
              ),
            ),
          );
    if (!mounted || result == null) return;
    if (!result) {
      reset();
      return;
    }
    c.filter((f) => f.take(draft));
  }
}
