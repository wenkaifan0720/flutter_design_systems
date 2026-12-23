part of '../stint_brutal.dart';

extension _Tasks on _StudioState {
  Widget tasks() => NavigatorPopHandler<void>(
    onPopWithResult: (_) => navigator.currentState?.maybePop(),
    // The routes keep nodes of their own, as the app's navigator's do. Under
    // a container that merges, a route's node comes only when a list opens
    // over it, and on the web the field's input moves into it and loses the
    // focus the tap just gave it.
    child: Semantics(
      explicitChildNodes: true,
      child: Navigator(
        key: navigator,
        onGenerateRoute: (_) => PageRouteBuilder<void>(
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (ctx, _, _) => ListenableBuilder(
            listenable: c,
            builder: (_, _) => LayoutBuilder(
              builder: (_, panes) {
                // Side by side, each pane has its own toaster: a notice
                // stands in the pane it is about, never across the seam. A
                // table takes the whole width, and a task opens over it.
                final wide = PaneNotices.sideBySideAt(panes.maxWidth);
                final table = wide && c.taskLayout == TaskLayout.table;
                final sideBySide = wide && !table;
                return RawListDetail<String>(
                  sideBySide: sideBySide,
                  selectedItem: c.draft?.task.id,
                  onSelectedItemChanged: (id) {
                    if (id == null) c.openTask(null);
                  },
                  listWidth: 484,
                  // Beside the detail the list closes on a rule, as the rail does.
                  listBuilder: (ctx) => notices.list(
                    sideBySide: sideBySide,
                    child: sideBySide
                        ? DecoratedBox(
                            position: DecorationPosition.foreground,
                            decoration: BoxDecoration(
                              border: BorderDirectional(
                                end: BorderSide(
                                  color: ctx.brutalTheme.colors.foreground,
                                  width: ctx.brutalTheme.borderWidth,
                                ),
                              ),
                            ),
                            child: taskList(wide: wide, table: table),
                          )
                        : taskList(wide: wide, table: table),
                  ),
                  detailRouteBuilder: (build) =>
                      BrutalPageRoute<void>(builder: build),
                  detailBuilder: (_, id) => notices.detail(
                    sideBySide: sideBySide,
                    child: _Editor(key: ValueKey(id), studio: this, id: id),
                  ),
                  emptyDetailBuilder: (_) => BrutalScreen(
                    topBar: BrutalAppBar(title: Text(w.taskDetail)),
                    body: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 24,
                      children: [
                        Visibility(
                          visible: c.hasRowToOpen,
                          child: BrutalStateView(
                            state: BrutalState.empty,
                            icon: const Icon(LucideIcons.mousePointer2),
                            title: Text(w.chooseTask),
                            message: Text(w.chooseTaskHelp),
                          ),
                        ),
                        if (c.state == DataState.ready &&
                            c.openTasks.isNotEmpty)
                          BrutalListGroup(
                            header: Text(w.byProject),
                            children: [
                              for (final p in projects)
                                BrutalListTile(
                                  title: Text(w.text(p.name)),
                                  subtitle: Text(w.openTasks),
                                  trailing: Text(
                                    w.number(
                                      c.openTasks
                                          .where((t) => t.project == p.id)
                                          .length,
                                    ),
                                    style:
                                        context.brutalTheme.textTheme.headline,
                                  ),
                                  onTap: () => c.filter((f) {
                                    f.status = TaskStatus.open;
                                    f.projects = {p.id};
                                  }),
                                ),
                            ],
                          ),
                      ],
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

  /// Opens a new task, once the open one may be left.
  Future<void> create() async {
    if (await mayLeave() && mounted) c.newTask();
  }

  /// A table opens tasks over it: an open one closes first.
  Future<void> show(TaskLayout layout) async {
    if (layout == TaskLayout.table && c.draft != null) {
      if (!await mayLeave() || !mounted) return;
      c.openTask(null);
    }
    c.showLayout(layout);
  }

  /// [wide]: a window that takes a table; [table]: the tasks show as one.
  /// New task floats at the list's foot, the look's one floating key.
  Widget taskList({required bool wide, required bool table}) {
    final result = c.visible, f = c.filters;
    final filtered = c.data.tasks.isNotEmpty && f.active;
    return BrutalPullToRefresh(
      onRefresh: c.refresh,
      child: Stack(
        children: [
          Positioned.fill(child: _taskScreen(wide, table, result, filtered)),
          if (!c.selecting)
            // Its face ends on the rows' end edge, the page's margin.
            PositionedDirectional(
              end: BrutalSpacing.pageMargin(MediaQuery.sizeOf(context).width),
              bottom: 16,
              child: BrutalFloatingButton(
                icon: const Icon(LucideIcons.plus),
                tooltip: w.newTask,
                label: Text(w.newTask),
                onPressed: create,
              ),
            ),
        ],
      ),
    );
  }

  Widget _taskScreen(bool wide, bool table, List<Task> result, bool filtered) {
    final f = c.filters;
    return BrutalScreen(
      topBar: bar(w.tasks, refresh: true),
      body: Column(
        key: const ValueKey('task-column'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          BrutalSearchField(
            controller: search,
            hintText: w.titleOrId,
            semanticLabel: w.search,
            clearLabel: w.clear,
            onChanged: (q) => c.filter((f) => f.search = q),
          ),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              filtersKey(wide),
              BrutalButton(
                child: Text(c.selecting ? w.stopSelecting : w.select),
                onPressed: () => c.toggleSelection(),
              ),
              if (wide)
                BrutalSegmentedButton<TaskLayout>(
                  semanticLabel: w.view,
                  segments: [
                    for (final l in TaskLayout.values)
                      BrutalSegment(value: l, label: Text(w.layoutName(l))),
                  ],
                  value: c.taskLayout,
                  onChanged: show,
                ),
            ],
          ),
          if (c.selecting)
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                Semantics(
                  liveRegion: true,
                  child: Text(
                    w.selected(c.selected.length),
                    style: context.brutalTheme.textTheme.label,
                  ),
                ),
                BrutalButton.text(
                  onPressed: c.selectResults,
                  child: Text(w.selectAll),
                ),
                // Off until a row is picked.
                BrutalButtonGroup(
                  semanticLabel: w.actions,
                  items: [
                    for (final act in acts(c.selected))
                      BrutalButtonGroupItem(
                        icon: Icon(act.glyph),
                        tooltip: act.name,
                        onPressed: c.selected.isEmpty ? null : act.run,
                      ),
                  ],
                ),
              ],
            ),
          if (f.count > 0)
            RawChipGroup(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (f.status != TaskStatus.all)
                  filterChip(
                    w.statusName(f.status),
                    () => c.filter((f) => f.status = TaskStatus.all),
                  ),
                for (final id in f.projects)
                  filterChip(
                    c.projectName(id),
                    () => c.filter(
                      (f) => f.projects = {...f.projects}..remove(id),
                    ),
                  ),
                for (final id in f.assignees)
                  filterChip(
                    c.personName(id),
                    () => c.filter(
                      (f) => f.assignees = {...f.assignees}..remove(id),
                    ),
                  ),
                for (final label in f.labels)
                  filterChip(
                    w.labelName(label),
                    () => c.filter(
                      (f) => f.labels = {...f.labels}..remove(label),
                    ),
                  ),
              ],
            ),
          loaded(
            () => result.isEmpty
                ? BrutalStateView(
                    state: BrutalState.empty,
                    title: Text(filtered ? w.noMatches : w.noTasks),
                    message: Text(filtered ? w.searchHelp : w.allClear),
                    actions: [
                      if (filtered)
                        BrutalButton(onPressed: reset, child: Text(w.reset)),
                    ],
                  )
                : table
                ? taskTable(result.length)
                : BrutalListGroup(
                    key: const ValueKey('task-rows'),
                    header: Text(w.totalTasks(result.length)),
                    children: [for (final t in result) row(t)],
                  ),
          ),
          // Room for New task, floating over the list's foot, so the last
          // row scrolls clear of it.
          if (!c.selecting) const SizedBox(height: 72),
        ],
      ),
    );
  }

  /// The tasks as a table: a press on a heading sorts, a row opens its task
  /// (or, while selecting, picks it), and done tasks come a page at a time
  /// under it.
  Widget taskTable(int count) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      Text(w.totalTasks(count), style: context.brutalTheme.textTheme.label),
      BrutalDataTable<Task>(
        controller: tasksTable,
        selectable: c.selecting,
        onActivate: open,
        cell: tasksTable.textOf,
      ),
    ],
  );

  BrutalChip filterChip(String value, VoidCallback remove) => BrutalChip(
    label: Text(value),
    selected: true,
    icon: Icon(LucideIcons.x),
    onSelected: (_) => remove(),
  );
  void reset() {
    search.clear();
    c.filter((f) => f.reset());
  }

  Widget row(Task t) {
    final ids = {t.id};
    final chosen = c.selecting
        ? c.selected.contains(t.id)
        : c.draft?.task.id == t.id;
    final tile = StintRow(
      row: BrutalListTile(
        title: Text(w.text(t.title)),
        subtitle: Text(
          '${c.projectName(t.project)}${w.dot}${w.shortDate(t.due)}',
        ),
        selected: chosen,
        onTap: () => c.selecting ? c.toggleSelection(t.id) : open(t),
        trailing: const StintRowSpace(),
        style: const BrutalStyle(
          padding: WidgetStatePropertyAll(
            EdgeInsetsDirectional.fromSTEB(16, 12, 0, 12),
          ),
        ),
      ),
      // The menu key stands flush with the row's end; the row's fill runs
      // under it.
      control: c.selecting
          ? Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: _OnInk(
                on: chosen,
                child: BrutalCheckbox(
                  value: chosen,
                  semanticLabel: w.text(t.title),
                  onChanged: (_) => c.toggleSelection(t.id),
                ),
              ),
            )
          : actionMenu(ids, '${w.actions}${w.dot}${t.id}', onInk: chosen),
    );
    return ColoredBox(
      color: context.brutalTheme.colors.surface,
      child: c.selecting
          ? tile
          : BrutalSwipeRow(
              key: ValueKey(t.id),
              startActions: [
                BrutalSwipeAction(
                  label: Text(t.done ? w.reopen : w.complete),
                  icon: Icon(LucideIcons.check),
                  onPressed: () =>
                      change(ids, () => c.changeTasks(ids, done: !t.done)),
                ),
              ],
              endActions: [
                BrutalSwipeAction(
                  label: Text(w.delete),
                  icon: Icon(LucideIcons.trash2),
                  isDestructiveAction: true,
                  onPressed: () => remove(ids),
                ),
              ],
              child: tile,
            ),
    );
  }

  Future<void> change(Set<String> ids, VoidCallback action) async {
    if (ids.contains(c.draft?.task.id) && !await mayLeave()) return;
    if (mounted) action();
  }

  void remove(Set<String> ids) => change(ids, () {
    final removed = c.deleteTasks(ids);
    showBrutalToast(
      notices.forList(context),
      w.deleted,
      actionLabel: w.undo,
      onAction: () => c.undoDelete(removed),
    );
  });

  /// What can be done to these tasks, in a row's menu and on the picked rows'
  /// toolbar alike.
  List<({String name, IconData glyph, VoidCallback run, bool destructive})>
  acts(Set<String> ids) {
    final done =
        ids.isNotEmpty &&
        c.data.tasks.where((t) => ids.contains(t.id)).every((t) => t.done);
    return [
      (
        name: done ? w.reopen : w.complete,
        glyph: LucideIcons.check,
        run: () => change(ids, () => c.changeTasks(ids, done: !done)),
        destructive: false,
      ),
      (
        name: w.move,
        glyph: LucideIcons.folderInput,
        run: () => move(ids),
        destructive: false,
      ),
      (
        name: w.delete,
        glyph: LucideIcons.trash2,
        run: () => remove(ids),
        destructive: true,
      ),
    ];
  }

  Future<void> move(Set<String> ids) async {
    final p = await showBrutalActionSheet<String>(
      context: context,
      title: w.move,
      cancelLabel: w.cancel,
      actions: [
        for (final p in projects)
          BrutalSheetAction(label: Text(w.text(p.name)), value: p.id),
      ],
    );
    if (p != null && mounted) {
      await change(ids, () => c.changeTasks(ids, project: p));
    }
  }

  /// The menu of what can be done with [ids]; [onInk] on a chosen row's fill.
  Widget actionMenu(Set<String> ids, String label, {bool onInk = false}) =>
      BrutalMenu(
        semanticLabel: label,
        alignEnd: true,
        builder: (_, toggle, _) => _OnInk(
          on: onInk,
          child: BrutalIconButton.plain(
            icon: const Icon(LucideIcons.ellipsis),
            tooltip: label,
            onPressed: toggle,
          ),
        ),
        items: [
          for (final act in acts(ids))
            BrutalMenuItem(
              label: Text(act.name),
              icon: Icon(act.glyph),
              isDestructiveAction: act.destructive,
              onPressed: act.run,
            ),
        ],
      );

  /// Filters opens under its key on a wide window, beside the list it
  /// changes, and changes it as it goes; elsewhere a sheet, changed on Apply.
  Widget filtersKey(bool wide) {
    final f = c.filters;
    Widget key(VoidCallback onPressed) => BrutalButton(
      onPressed: onPressed,
      child: Text(
        f.count == 0 ? w.filters : '${w.filters} (${w.number(f.count)})',
      ),
    );
    if (!wide) return key(filters);
    return BrutalPopover(
      semanticLabel: w.filters,
      width: 520,
      builder: (_, toggle, _) => key(toggle),
      content: (_, close) => ListenableBuilder(
        listenable: c,
        builder: (_, _) => SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              filterFields(c.filters, c.filter, live: true),
              Wrap(
                children: [
                  BrutalButton(onPressed: reset, child: Text(w.reset)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The fields of the filters [f]; [change] edits them, a sheet's copy or
  /// the list's own. People and labels each take several at once.
  Widget filterFields(
    TaskFilters f,
    void Function(void Function(TaskFilters) edit) change, {
    bool live = false,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      StintColumns(
        minWidth: 180,
        spacing: 16,
        children: [
          BrutalSelect(
            labelText: w.status,
            items: [
              for (final s in TaskStatus.values)
                BrutalSelectItem(value: s, label: Text(w.statusName(s))),
            ],
            value: f.status,
            onChanged: (v) => change((f) => f.status = v),
          ),
          BrutalSelect(
            labelText: w.sort,
            items: [
              for (final s in TaskSort.values)
                BrutalSelectItem(value: s, label: Text(w.sortName(s))),
            ],
            value: f.sort,
            onChanged: (v) => change((f) => f.sort = v),
          ),
        ],
      ),
      StintColumns(
        minWidth: 180,
        spacing: 16,
        children: [
          BrutalCheckboxGroup<String>(
            labelText: w.project,
            options: [for (final p in projects) p.id],
            labelOf: c.projectName,
            value: f.projects,
            onChanged: (v) => change((f) => f.projects = v),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              live
                  ? BrutalCheckboxGroup<String>(
                      labelText: w.assignee,
                      options: [for (final p in team) p.id],
                      labelOf: c.personName,
                      value: f.assignees,
                      onChanged: (v) => change((f) => f.assignees = v),
                    )
                  : BrutalTagInput<String>(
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
              live
                  ? BrutalCheckboxGroup<Label>(
                      labelText: w.labels,
                      options: Label.values,
                      labelOf: w.labelName,
                      value: f.labels,
                      onChanged: (v) => change((f) => f.labels = v),
                    )
                  : BrutalTagInput<Label>(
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
    await _raise<void>(
      context,
      (ctx) => BrutalSheet(
        title: Text(w.filters),
        onClose: () => Navigator.of(ctx).pop(),
        child: StatefulBuilder(
          builder: (ctx, set) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              filterFields(draft, (edit) => set(() => edit(draft))),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  BrutalButton.filled(
                    child: Text(w.apply),
                    onPressed: () {
                      c.filter((f) => f.take(draft));
                      Navigator.pop(ctx);
                    },
                  ),
                  BrutalButton(
                    child: Text(w.reset),
                    onPressed: () {
                      reset();
                      Navigator.pop(ctx);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The Tasks table on Brutal's own controller.
class _TaskTable extends BrutalTableController<Task> with TaskRows {
  _TaskTable(this.c)
    : super(
        rows: c.visible,
        rowKey: (t) => t.id,
        pageSize: TaskRows.pageSizeOf(c),
        columns: [for (final id in taskColumnIds) _TaskColumn(c, id)],
      ) {
    follow();
  }

  @override
  final StintController c;
}

/// A column whose heading follows the app's language; the title takes the
/// most room.
class _TaskColumn extends BrutalDataColumn<Task> {
  _TaskColumn(this.c, String id)
    : super(
        id: id,
        label: '',
        sortKey: taskSortKey(c, id),
        numeric: id == 'estimate',
        flex: id == 'title' ? 3 : 2,
      );

  final StintController c;

  @override
  String get label => taskHeading(c.words, id);
}

/// A short task sheet (Start a timer, Filters, Add entry): on a phone it
/// rises from the foot, edge to edge; from 600 px it stands framed in the
/// middle of the window, as Commands does, rather than hanging from the
/// window's foot.
Future<T?> _raise<T>(BuildContext context, WidgetBuilder sheet) {
  if (MediaQuery.sizeOf(context).width < 600) {
    return showBrutalSheet<T>(context: context, builder: sheet);
  }
  return showBrutalDialog<T>(
    context: context,
    builder: (ctx) => ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: 480,
        maxHeight: MediaQuery.sizeOf(ctx).height * 0.8,
      ),
      child: sheet(ctx),
    ),
  );
}

/// A control [on] a chosen row's fill, drawn in the page's paper; as the page
/// draws it otherwise.
class _OnInk extends StatelessWidget {
  const _OnInk({required this.on, required this.child});
  final bool on;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.brutalTheme, c = theme.colors;
    return BrutalTheme(
      data: on
          ? theme.copyWith(
              colors: c.copyWith(
                paper: c.foreground,
                surface: c.foreground,
                foreground: c.paper,
              ),
            )
          : theme,
      child: child,
    );
  }
}
