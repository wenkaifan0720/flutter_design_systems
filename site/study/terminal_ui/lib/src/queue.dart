part of '../stint_terminal.dart';

extension _Queue on _ConsoleState {
  List<TermSelectItem<String>> get projectChoices => [
    for (final p in projects)
      TermSelectItem(value: p.id, label: w.text(p.name)),
  ];
  Widget filterTag(
    String label,
    VoidCallback clear, {
    TermTone tone = TermTone.neutral,
  }) => TermTag(label: Text(label), tone: tone, onDeleted: clear);
  Widget queue() => NavigatorPopHandler<void>(
    onPopWithResult: (_) => navigator.currentState?.maybePop(),
    // The routes keep nodes of their own, as the app's navigator's do. Under
    // a container that merges, a route's node comes only when a list opens
    // over it, and on the web the field's input moves into it and loses the
    // focus the tap just gave it.
    child: Semantics(
      explicitChildNodes: true,
      child: Navigator(
        key: navigator,
        onGenerateRoute: (_) => TermPageRoute<void>(
          builder: (ctx) => ListenableBuilder(
            listenable: c,
            builder: (ctx, _) => LayoutBuilder(
              builder: (_, panes) {
                // Side by side, each pane has its own toaster: a notice
                // stands in the pane it is about, never across the seam.
                final wide = MediaQuery.sizeOf(ctx).width >= 1100;
                // A table takes the whole width, and a task opens over it.
                final table = wide && c.taskLayout == TaskLayout.table;
                final sideBySide =
                    !table && PaneNotices.sideBySideAt(panes.maxWidth);
                return RawListDetail<String>(
                  sideBySide: wide && !table,
                  // At 1380 and up the list takes a row's whole line: the title in
                  // its 30 cells (the longest, 27, and its mark) and the project
                  // and date beside it (24), neither cut. At 520 the row's three
                  // fifths cut both. At a large text size no width holds that
                  // line, and the task's pane keeps the larger share.
                  listWidth: MediaQuery.textScalerOf(ctx).scale(1) > 1.45
                      ? panes.maxWidth * .42
                      : MediaQuery.sizeOf(ctx).width >= 1380
                      ? 600
                      : 320,
                  selectedItem: c.draft?.task.id,
                  onSelectedItemChanged: (id) {
                    if (id == null) c.openTask(null);
                  },
                  listBuilder: (_) => notices.list(
                    sideBySide: sideBySide,
                    child: queueList(wide: wide, table: table),
                  ),
                  detailBuilder: (_, id) => notices.detail(
                    sideBySide: sideBySide,
                    child: _Editor(key: ValueKey(id), console: this, id: id),
                  ),
                  detailRouteBuilder: (build) =>
                      TermPageRoute<void>(builder: build),
                  emptyDetailBuilder: (_) => _Page(
                    children: [
                      // The ask stands only beside a row to open; with none, its
                      // pane is left out rather than drawn as an empty box one
                      // line tall.
                      if (c.hasRowToOpen)
                        TermPane(
                          title: Text(w.taskDetail),
                          child: TermEmptyState(
                            glyph: Text('>'),
                            title: Text(w.chooseTask),
                            message: Text(w.chooseTaskHelp),
                          ),
                        ),
                      if (c.state == DataState.ready && c.data.tasks.isNotEmpty)
                        TermPane(
                          title: Text(w.byProject),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final p in projects)
                                _Line(
                                  name: w.text(p.name),
                                  meta:
                                      '${w.number(c.openTasks.where((t) => t.project == p.id).length)}${w.dot}${w.openTasks}',
                                  mark: '#',
                                  onOpen: () => c.filter((f) {
                                    f.status = TaskStatus.open;
                                    f.projects = {p.id};
                                  }),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    ),
  );
  void reset() {
    query.clear();
    c.filter((f) => f.reset());
  }

  /// Opens a new task, once the open one may be left.
  Future<void> create() async {
    if (await leave() && mounted) c.newTask();
  }

  /// A table opens tasks over it: an open one closes first.
  Future<void> show(TaskLayout layout) async {
    if (layout == TaskLayout.table && c.draft != null) {
      if (!await leave() || !mounted) return;
      c.openTask(null);
    }
    c.showLayout(layout);
  }

  /// [wide]: a window that takes a table; [table]: the tasks show as one.
  Widget queueList({required bool wide, required bool table}) {
    final f = c.filters,
        list = c.visible,
        empty = f.active && c.data.tasks.isNotEmpty;
    return TermPullToRefresh(
      onRefresh: c.refresh,
      child: _Page(
        children: [
          _Heading(w.tasks),
          TermTextField(
            key: const ValueKey('search-tasks'),
            labelText: w.search,
            prompt: Text('/'),
            controller: query,
            textInputAction: TextInputAction.search,
            onChanged: (v) => c.filter((f) => f.search = v),
          ),
          Wrap(
            spacing: context.termGrid.cellWidth,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (!c.selecting)
                TermButton(label: Text(w.newTask), onPressed: create),
              filtersKey(wide),
              TermButton(
                label: Text(c.selecting ? w.stopSelecting : w.select),
                onPressed: () => c.toggleSelection(),
              ),
              TermButton(label: Text(w.refresh), onPressed: c.refresh),
            ],
          ),
          if (wide)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TermToggleGroup<TaskLayout>(
                semanticLabel: w.view,
                options: TaskLayout.values,
                selected: {c.taskLayout},
                labelOf: w.layoutName,
                onSelectionChanged: (next) => show(next.first),
              ),
            ),
          if (f.count > 0)
            RawChipGroup(
              spacing: context.termGrid.cellWidth,
              runSpacing: 8,
              children: [
                if (f.status != TaskStatus.all)
                  filterTag(
                    w.statusName(f.status),
                    () => c.filter((v) => v.status = TaskStatus.all),
                    tone: TermTone.info,
                  ),
                for (final id in f.projects)
                  filterTag(
                    c.projectName(id),
                    () => c.filter(
                      (v) => v.projects = {...v.projects}..remove(id),
                    ),
                  ),
                for (final id in f.assignees)
                  filterTag(
                    c.personName(id),
                    () => c.filter(
                      (v) => v.assignees = {...v.assignees}..remove(id),
                    ),
                  ),
                for (final label in f.labels)
                  filterTag(
                    w.labelName(label),
                    () => c.filter(
                      (v) => v.labels = {...v.labels}..remove(label),
                    ),
                  ),
              ],
            ),
          if (c.selecting) ...[
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(w.selected(c.selected.length), style: ink.boldStyle),
                TermLink(label: Text(w.selectAll), onPressed: c.selectResults),
              ],
            ),
            bulk(Set.of(c.selected)),
          ],
          content(
            () => list.isEmpty
                ? TermPane(
                    child: TermEmptyState(
                      title: Text(empty ? w.noMatches : w.noTasks),
                      message: Text(empty ? w.searchHelp : w.allClear),
                      action: empty
                          ? TermButton(label: Text(w.reset), onPressed: reset)
                          : null,
                    ),
                  )
                : table
                ? TermPane(
                    key: const ValueKey('task-table'),
                    title: Text(w.totalTasks(list.length)),
                    child: taskTable(),
                  )
                : TermPane(
                    key: const ValueKey('task-rows'),
                    title: Text(w.totalTasks(list.length)),
                    padding: EdgeInsets.zero,
                    child: LayoutBuilder(
                      builder: (ctx, box) {
                        final columns = _columns(ctx, list, box.maxWidth);
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final (i, t) in list.indexed) ...[
                              if (i > 0) const _RowRule(),
                              row(t, columns),
                            ],
                          ],
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  /// The columns of rows on one line: the longest name whole, and beside it
  /// the project and the date, or the date alone where the two have no room.
  /// A narrow list stands each row's words in lines, with both.
  ({int titles, bool projects}) _columns(
    BuildContext context,
    List<Task> list,
    double width,
  ) {
    final grid = context.termGrid;
    int longest(String Function(Task) words) => list.fold(
      0,
      (most, t) =>
          math.max(most, (grid.widthOf(words(t)) / grid.cellWidth).ceil()),
    );
    // The mark, a cell and the name.
    final titles = math.max(30, longest((t) => w.text(t.title)) + 3);
    // A row gives its menu key three cells, or a finger's target, and a cell.
    final key =
        math.max(termMinTapTargetSize(context).width, grid.cols(3)) +
        grid.cellWidth;
    final room = grid.colsIn(width - key);
    return (
      titles: titles,
      // By the rest it stands in lines, or keeps a cell at each edge.
      projects:
          room < TermListTile.besideCols ||
          titles + 1 + longest(_projectAndDate) <= room - 2,
    );
  }

  String _projectAndDate(Task t) =>
      '${c.projectName(t.project)}${w.dot}${w.shortDate(t.due)}';

  Widget row(Task t, ({int titles, bool projects}) columns) {
    final title = w.text(t.title),
        meta = columns.projects ? _projectAndDate(t) : w.shortDate(t.due);
    return _Line(
      name: title,
      meta: meta,
      mark: t.done ? '✓' : '·',
      titleCols: columns.titles,
      onOpen: () => c.selecting ? c.toggleSelection(t.id) : open(t),
      selected: c.selecting
          ? c.selected.contains(t.id)
          : c.draft?.task.id == t.id,
      accessibleName:
          '$title, ${c.projectName(t.project)}, ${w.shortDate(t.due)}',
      action: c.selecting
          ? TermCheckbox(
              value: c.selected.contains(t.id),
              semanticLabel: title,
              onChanged: (_) => c.toggleSelection(t.id),
            )
          : TermMenu(
              semanticLabel: '${w.actions}${w.dot}${t.id}',
              anchorBuilder: (ctx, a) =>
                  act('⋯', '${w.actions}${w.dot}${t.id}', a.toggle),
              items: [
                for (final act in acts({t.id})) menuItem(act),
              ],
            ),
    );
  }

  /// What can be done with the tasks [ids]: a row's menu and the toolbar over
  /// the picked rows offer the same.
  List<({String label, bool danger, VoidCallback run})> acts(Set<String> ids) {
    final done =
        ids.isNotEmpty &&
        c.data.tasks.where((t) => ids.contains(t.id)).every((t) => t.done);
    Future<void> change(VoidCallback make) async {
      if (ids.contains(c.draft?.task.id) && !await leave()) return;
      if (mounted) make();
    }

    return [
      (
        label: done ? w.reopen : w.complete,
        danger: false,
        run: () => change(() => c.changeTasks(ids, done: !done)),
      ),
      (label: w.move, danger: false, run: () => change(() => move(ids))),
      (label: w.delete, danger: true, run: () => change(() => remove(ids))),
    ];
  }

  Future<void> move(Set<String> ids) async {
    final project = await showTermActionSheet<String>(
      context: context,
      title: Text(w.move),
      cancelLabel: w.cancel,
      actions: [
        for (final p in projects)
          TermSheetAction(value: p.id, label: Text(w.text(p.name))),
      ],
    );
    if (mounted && project != null) c.changeTasks(ids, project: project);
  }

  void remove(Set<String> ids) {
    final deleted = c.deleteTasks(ids);
    showTermToast(
      notices.forList(context),
      message: w.deleted,
      actionLabel: w.undo,
      onAction: () => c.undoDelete(deleted),
      duration: const Duration(seconds: 8),
    );
  }

  TermMenuItem menuItem(({String label, bool danger, VoidCallback run}) act) =>
      TermMenuItem(
        label: Text(act.label),
        isDestructiveAction: act.danger,
        onPressed: act.run,
      );

  /// The picked tasks' commands on one line; what does not fit it folds into
  /// the menu at its end.
  Widget bulk(Set<String> ids) {
    final commands = acts(ids);
    return TermToolbar(
      semanticLabel: w.actions,
      overflowBuilder: (_, hidden) => TermMenu(
        semanticLabel: w.more,
        anchorBuilder: (_, menu) =>
            act('⋯', w.more, ids.isEmpty ? null : menu.toggle),
        items: [for (final i in hidden) menuItem(commands[i])],
      ),
      children: [
        for (final command in commands)
          TermButton(
            label: Text(command.label),
            isDestructiveAction: command.danger,
            onPressed: ids.isEmpty ? null : command.run,
          ),
      ],
    );
  }

  /// The tasks as a table, with their pages under it when there are more
  /// than one.
  Widget taskTable() => ListenableBuilder(
    listenable: c.table,
    builder: (ctx, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ctx.termGrid.lineHeight / 2,
      children: [
        TermDataTable<Task>(
          controller: c.table,
          // The title takes the room the others leave.
          widths: const {
            'project': 16,
            'assignee': 14,
            'due': 8,
            'estimate': 9,
          },
          cellBuilder: (_, task, column) => Text(c.table.text(task, column)),
          selectable: c.selecting,
          onActivate: open,
        ),
        if (c.table.pageCount > 1)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TermPagination(
              page: c.table.page + 1,
              pageCount: c.table.pageCount,
              onChanged: (page) => c.table.goToPage(page - 1),
            ),
          ),
      ],
    ),
  );

  /// Filters opens under its key on a wide window, beside the list it
  /// changes, and changes it as it goes; elsewhere a panel, changed on
  /// Apply.
  Widget filtersKey(bool wide) {
    final f = c.filters;
    Widget key(VoidCallback onPressed) => TermButton(
      label: Text(f.count == 0 ? w.filters : w.filtersKey(f.count)),
      onPressed: onPressed,
    );
    if (!wide) return key(filterQueue);
    return TermPopover(
      semanticLabel: w.filters,
      cols: 56,
      anchorBuilder: (_, anchor) => key(anchor.toggle),
      builder: (ctx) => ConstrainedBox(
        constraints: BoxConstraints(
          // Its lines run a full row tall: it takes more of the window
          // than half, so the fields fit without a scroll.
          maxHeight: MediaQuery.sizeOf(ctx).height * .6,
        ),
        child: ListenableBuilder(
          listenable: c,
          builder: (ctx, _) => SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: ctx.termGrid.lineHeight / 2,
              children: [
                filterFields(c.filters, c.filter, live: true),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TermButton(label: Text(w.reset), onPressed: reset),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The fields of the filters [f]; [change] edits them, a panel's copy or
  /// the list's own. People and labels each take several at once: [live],
  /// in the popover, as groups of checks, since a field's list would close
  /// the popover it opens from.
  Widget filterFields(
    TaskFilters f,
    void Function(void Function(TaskFilters) edit) change, {
    bool live = false,
  }) => Builder(
    builder: (ctx) {
      final project = TermCheckboxGroup<String>(
        labelText: w.project,
        options: [for (final p in projects) p.id],
        labelOf: c.projectName,
        value: f.projects,
        onChanged: (v) => change((f) => f.projects = v),
      );
      final gap = ctx.termGrid.lineHeight / 2;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: gap,
        children: [
          TermSelect.inline(
            labelCols: 11,
            labelText: w.status,
            value: f.status,
            items: [
              for (final s in TaskStatus.values)
                TermSelectItem(value: s, label: w.statusName(s)),
            ],
            onChanged: (v) => change((f) => f.status = v),
          ),
          TermSelect.inline(
            labelCols: 11,
            labelText: w.sort,
            value: f.sort,
            items: [
              for (final s in TaskSort.values)
                TermSelectItem(value: s, label: w.sortName(s)),
            ],
            onChanged: (v) => change((f) => f.sort = v),
          ),
          StintColumns(
            minWidth: 180,
            spacing: ctx.termGrid.cellWidth,
            children: live
                ? [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: gap,
                      children: [
                        project,
                        TermCheckboxGroup<Label>(
                          labelText: w.labels,
                          options: Label.values,
                          labelOf: w.labelName,
                          value: f.labels,
                          onChanged: (v) => change((f) => f.labels = v),
                        ),
                      ],
                    ),
                    TermCheckboxGroup<String>(
                      labelText: w.assignee,
                      options: [for (final p in team) p.id],
                      labelOf: c.personName,
                      value: f.assignees,
                      onChanged: (v) => change((f) => f.assignees = v),
                    ),
                  ]
                : [
                    project,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: gap,
                      children: [
                        TermTagInput<String>(
                          labelText: w.assignee,
                          hintText: w.anyone,
                          options: [for (final p in team) p.id],
                          displayStringForOption: c.personName,
                          values: [
                            for (final p in team)
                              if (f.assignees.contains(p.id)) p.id,
                          ],
                          onChanged: (v) =>
                              change((f) => f.assignees = v.toSet()),
                        ),
                        TermTagInput<Label>(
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
    },
  );

  Future<void> filterQueue() async {
    final draft = c.filters.copy();
    final result = await _raise<bool>(
      context: context,
      semanticLabel: w.filters,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => _Panel(
          title: w.filters,
          footer: 'Esc${w.dot}${w.cancel}',
          actions: [
            TermButton.filled(
              label: Text(w.apply),
              onPressed: () => Navigator.pop(ctx, true),
            ),
            TermButton(
              label: Text(w.reset),
              onPressed: () => Navigator.pop(ctx, false),
            ),
          ],
          child: filterFields(draft, (edit) => set(() => edit(draft))),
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

/// The rule between two rows of a framed list, run into the frame's line at
/// both ends, a tee as `├──┤` draws it: the pane's rows stand half a cell
/// inside its line, and a rule stopping there left a gap at each end.
class _RowRule extends StatelessWidget {
  const _RowRule();

  @override
  Widget build(BuildContext context) {
    final half = context.termGrid.cellWidth / 2;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Its height, from the rule itself.
        const Opacity(opacity: 0, child: TermDivider()),
        PositionedDirectional(
          start: -half,
          end: -half,
          top: 0,
          bottom: 0,
          child: const TermDivider(),
        ),
      ],
    );
  }
}
