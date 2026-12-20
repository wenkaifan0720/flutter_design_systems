part of '../stint_studio.dart';

enum _TaskAction { done, move, delete }

extension _TaskDesk on _WorkspaceState {
  Widget tasks() => NavigatorPopHandler<void>(
    onPopWithResult: (_) => taskNavigator.currentState?.maybePop(),
    // The routes keep nodes of their own, as the app's navigator's do. Under
    // a container that merges, a route's node comes only when a list opens
    // over it, and on the web the field's input moves into it and loses the
    // focus the tap just gave it.
    child: Semantics(
      explicitChildNodes: true,
      child: Navigator(
        key: taskNavigator,
        onGenerateRoute: (_) => _root(
          (_) => ListenableBuilder(
            listenable: c,
            builder: (_, _) => LayoutBuilder(
              builder: (_, panes) {
                // Side by side, each pane has its own toaster: a notice
                // stands in the pane it is about, never across the seam.
                final wide = PaneNotices.sideBySideAt(panes.maxWidth);
                // A table takes the whole width, and a task opens over it.
                final table = wide && c.taskLayout == TaskLayout.table;
                final sideBySide = wide && !table;
                return RawListDetail<String>(
                  sideBySide: sideBySide,
                  selectedItem: c.draft?.task.id,
                  onSelectedItemChanged: (id) {
                    if (id == null) c.openTask(null);
                  },
                  listWidth: 454,
                  listBuilder: (_) => notices.list(
                    sideBySide: sideBySide,
                    child: taskList(wide: wide, table: table),
                  ),
                  detailRouteBuilder: (builder) =>
                      StudioPageRoute<void>(builder: builder),
                  detailBuilder: (_, id) => notices.detail(
                    sideBySide: sideBySide,
                    child: LayoutBuilder(
                      builder: (_, box) => box.maxWidth < 96
                          ? const SizedBox.shrink()
                          : _TaskEditor(
                              key: ValueKey(id),
                              studio: this,
                              id: id,
                            ),
                    ),
                  ),
                  // The status view is a pane of glass of its own: one pane, set
                  // in the middle of the metal.
                  // Its bar stays, so the header runs the window's width.
                  emptyDetailBuilder: (_) => StudioScreen(
                    topBar: StudioAppBar(
                      automaticallyImplyLeading: false,
                      title: Text(w.taskDetail),
                    ),
                    scroll: false,
                    body: _centred(
                      Visibility(
                        visible: c.hasRowToOpen,
                        child: StudioStatusView(
                          title: Text(w.chooseTask),
                          message: Text(w.chooseTaskHelp),
                          icon: const Icon(LucideIcons.clipboardList),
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
  void resetFilters() {
    search.clear();
    c.filter((f) => f.reset());
  }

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
  Widget taskList({required bool wide, required bool table}) {
    final rows = c.visible,
        selected = c.selected,
        matches = c.filters.active && c.data.tasks.isNotEmpty;
    return Stack(
      children: [
        StudioScreen(
          topBar: StudioAppBar(
            title: Text(w.tasks),
            automaticallyImplyLeading: false,
            actions: [
              StudioIconButton(
                icon: const Icon(LucideIcons.refreshCw),
                tooltip: w.refresh,
                onPressed: c.refresh,
              ),
              command,
            ],
          ),
          body: data(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                StudioSearchField(
                  controller: search,
                  hintText: w.titleOrId,
                  clearLabel: w.clear,
                  semanticLabel: w.search,
                  onChanged: (v) => c.filter((f) => f.search = v),
                ),
                _Keys(
                  anchor: wide && !c.selecting ? filtersPopover : null,
                  actions: [
                    if (!c.selecting)
                      (
                        label: '${w.filters} (${w.number(c.filters.count)})',
                        act: filters,
                      ),
                    (
                      label: c.selecting ? w.stopSelecting : w.select,
                      act: () => c.toggleSelection(),
                    ),
                    if (c.selecting) (label: w.selectAll, act: c.selectResults),
                  ],
                ),
                if (wide)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: StudioSegmentedButton<TaskLayout>(
                      semanticLabel: w.view,
                      expand: false,
                      segments: [
                        for (final l in TaskLayout.values)
                          StudioSegment(value: l, label: Text(w.layoutName(l))),
                      ],
                      value: c.taskLayout,
                      onChanged: show,
                    ),
                  ),
                // The filters that are on, each a chip that turns it off: the
                // count on the Filters key, spelled out.
                if (c.filters.count > 0)
                  RawChipGroup(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final a in c.activeFilters)
                        StudioChip(
                          label: Text(a.label),
                          onDeleted: a.clear,
                          deleteLabel: w.remove(a.label),
                        ),
                    ],
                  ),
                Semantics(
                  liveRegion: c.selecting,
                  child: Text(
                    c.selecting
                        ? w.selected(selected.length)
                        : w.totalTasks(rows.length),
                    style: rack.textTheme.label.copyWith(
                      color: rack.colors.legend,
                    ),
                  ),
                ),
                // The bank is as wide as its keys.
                if (c.selecting)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    heightFactor: 1,
                    child: _selectionKeys(),
                  ),
                // The status view is a pane of glass of its own: one pane, not
                // one set in a display.
                if (rows.isEmpty)
                  StudioStatusView(
                    title: Text(matches ? w.noMatches : w.noTasks),
                    message: Text(matches ? w.searchHelp : w.allClear),
                    actionLabel: stintText(matches ? w.reset : null),
                    onAction: matches ? resetFilters : null,
                  )
                else if (table)
                  StudioDataTable<Task>(
                    controller: tasksTable,
                    cell: tasksTable.textOf,
                    selectable: c.selecting,
                    onActivate: open,
                  )
                else
                  StudioDisplay(
                    padding: EdgeInsets.zero,
                    // The chosen row's plate keeps to the pane's round
                    // corners.
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(
                        StudioTheme.of(context).radiusDisplay,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final t in rows) ...[
                            const StudioGroove(),
                            Builder(
                              builder: (context) {
                                final selected =
                                    c.selected.contains(t.id) ||
                                    c.draft?.task.id == t.id;
                                final colors = rack.colors;
                                return Semantics(
                                  selected: selected,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? Color.alphaBlend(
                                              colors.indicator.withValues(
                                                alpha: .12,
                                              ),
                                              colors.display,
                                            )
                                          : null,
                                      border: BorderDirectional(
                                        start: BorderSide(
                                          width: 3,
                                          color: selected
                                              ? colors.litLegend
                                              : const Color(0x00000000),
                                        ),
                                      ),
                                    ),
                                    child: Padding(
                                      // The menu key stands as far in from the
                                      // panel's edge as the row's mark does.
                                      padding: const EdgeInsetsDirectional.only(
                                        start: 3,
                                        end:
                                            3 +
                                            StudioSpacing.regular -
                                            StudioMetrics.recessInset,
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: // The open task's row is the current one, and its key
                                                // says so, not only the row around it.
                                                MergeSemantics(
                                                  child: Semantics(
                                                    selected: selected,
                                                    child: StudioListTile(
                                                      title: Text(
                                                        w.text(t.title),
                                                      ),
                                                      subtitle: Text(
                                                        '${c.projectName(t.project)}${w.dot}${w.shortDate(t.due).replaceAll(' ', '\u00a0')}',
                                                      ),
                                                      leading: c.selecting
                                                          ? Icon(
                                                              c.selected
                                                                      .contains(
                                                                        t.id,
                                                                      )
                                                                  ? LucideIcons
                                                                        .squareCheck
                                                                  : LucideIcons
                                                                        .square,
                                                              size: 18,
                                                            )
                                                          // Lit on the chosen row only, as Studio
                                                          // lights its chosen place and segment:
                                                          // amber is its "selected" light.
                                                          : StudioLamp(
                                                              on: selected,
                                                            ),
                                                      showChevron: false,
                                                      onTap: () => c.selecting
                                                          ? c.toggleSelection(
                                                              t.id,
                                                            )
                                                          : open(t),
                                                    ),
                                                  ),
                                                ),
                                          ),
                                          rowMenu({
                                            t.id,
                                          }, '${w.actions}${w.dot}${t.id}'),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                // Room under the last row for the New task key.
                if (!c.selecting) const SizedBox(height: 56),
              ],
            ),
          ),
        ),
        if (!c.selecting)
          PositionedDirectional(
            end: 16,
            bottom: 16 + MediaQuery.paddingOf(context).bottom,
            child: StudioFloatingKey.extended(
              icon: const Icon(LucideIcons.plus),
              label: Text(w.newTask),
              onPressed: create,
            ),
          ),
      ],
    );
  }

  /// The commands on the picked rows, off while none is; those the pane has
  /// no room for go under More.
  Widget _selectionKeys() {
    final items = _taskItems(c.selected), off = c.selected.isEmpty;
    return StudioToolbar(
      semanticLabel: w.actions,
      overflowBuilder: (_, hidden) => StudioMenu(
        semanticLabel: w.more,
        alignEnd: true,
        items: [for (final i in hidden) items[i]],
        builder: (_, toggle, open) => StudioIconButton(
          icon: const Icon(LucideIcons.ellipsis),
          tooltip: w.more,
          selected: open,
          onPressed: off ? null : toggle,
        ),
      ),
      children: [
        for (final item in items)
          StudioButton(
            item.label,
            icon: item.icon,
            isDestructiveAction: item.isDestructiveAction,
            onPressed: off ? null : item.onPressed,
          ),
      ],
    );
  }

  List<StudioMenuItem> _taskItems(Set<String> picked) {
    final ids = Set.of(picked);
    final complete =
        ids.isNotEmpty &&
        c.data.tasks.where((t) => ids.contains(t.id)).every((t) => t.done);
    return [
      StudioMenuItem(
        label: Text(complete ? w.reopen : w.complete),
        icon: const Icon(LucideIcons.check),
        onPressed: () => taskAction(ids, _TaskAction.done, complete),
      ),
      StudioMenuItem(
        label: Text(w.move),
        icon: const Icon(LucideIcons.folder),
        onPressed: () => taskAction(ids, _TaskAction.move, complete),
      ),
      StudioMenuItem(
        label: Text(w.delete),
        icon: const Icon(LucideIcons.trash2),
        isDestructiveAction: true,
        onPressed: () => taskAction(ids, _TaskAction.delete, complete),
      ),
    ];
  }

  Widget rowMenu(Set<String> ids, String label) => StudioMenu(
    semanticLabel: label,
    alignEnd: true,
    items: _taskItems(ids),
    builder: (_, toggle, expanded) => StudioIconButton(
      icon: const Icon(LucideIcons.ellipsis),
      selected: expanded,
      tooltip: label,
      onPressed: toggle,
    ),
  );

  Future<void> taskAction(
    Set<String> ids,
    _TaskAction operation,
    bool done,
  ) async {
    if (ids.contains(c.draft?.task.id) && !await mayLeave()) return;
    if (!mounted) return;
    switch (operation) {
      case _TaskAction.done:
        c.changeTasks(ids, done: !done);
      case _TaskAction.delete:
        final removed = c.deleteTasks(ids);
        showStudioToast(
          notices.forList(context),
          w.deleted,
          actionLabel: w.undo,
          onAction: () => c.undoDelete(removed),
        );
      case _TaskAction.move:
        final project = await showStudioActionSheet<String>(
          context: context,
          title: w.move,
          cancelLabel: w.cancel,
          actions: [
            for (final p in projects)
              StudioSheetAction(
                value: p.id,
                label: Text(w.text(p.name)),
                icon: const Icon(LucideIcons.folder),
              ),
          ],
        );
        if (mounted && project != null) c.changeTasks(ids, project: project);
    }
  }

  /// Filters opens under its [key] on a wide window, beside the list it
  /// changes, and changes it as it goes.
  Widget filtersPopover(Widget Function(VoidCallback act) key) => StudioPopover(
    semanticLabel: w.filters,
    width: 520,
    builder: (_, toggle, _) => key(toggle),
    content: (ctx, _) => ConstrainedBox(
      constraints: BoxConstraints(
        // The panel opens under a key near the top of the window: it may
        // take all but the head and a margin before it scrolls.
        maxHeight: (MediaQuery.sizeOf(ctx).height - 240).clamp(
          240.0,
          double.infinity,
        ),
      ),
      child: ListenableBuilder(
        listenable: c,
        builder: (_, _) => SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              filterFields(c.filters, c.filter, live: true),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: StudioButton(Text(w.reset), onPressed: resetFilters),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  /// The fields of the filters [f]; [change] edits them, a window's copy or
  /// the list's own. People and labels each take several at once: [live],
  /// in the popover, as groups of checks, since a field's list would close
  /// the popover it opens from.
  Widget filterFields(
    TaskFilters f,
    void Function(void Function(TaskFilters) edit) change, {
    bool live = false,
  }) {
    final project = StudioCheckboxGroup<String>(
      labelText: w.project,
      options: [for (final p in projects) p.id],
      labelOf: c.projectName,
      value: f.projects,
      onChanged: (v) => change((f) => f.projects = v),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        StintColumns(
          minWidth: 180,
          spacing: 12,
          children: [
            StudioSelect(
              labelText: w.status,
              value: f.status,
              items: [
                for (final s in TaskStatus.values)
                  StudioSelectItem(value: s, label: w.statusName(s)),
              ],
              onChanged: (v) => change((f) => f.status = v),
            ),
            StudioSelect(
              labelText: w.sort,
              value: f.sort,
              items: [
                for (final s in TaskSort.values)
                  StudioSelectItem(value: s, label: w.sortName(s)),
              ],
              onChanged: (v) => change((f) => f.sort = v),
            ),
          ],
        ),
        StintColumns(
          minWidth: 180,
          spacing: 12,
          children: live
              ? [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [
                      project,
                      StudioCheckboxGroup<Label>(
                        labelText: w.labels,
                        options: Label.values,
                        labelOf: w.labelName,
                        value: f.labels,
                        onChanged: (v) => change((f) => f.labels = v),
                      ),
                    ],
                  ),
                  StudioCheckboxGroup<String>(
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
                    spacing: 12,
                    children: [
                      StudioTagInput<String>(
                        labelText: w.assignee,
                        hintText: w.anyone,
                        options: [for (final p in team) p.id],
                        labelOf: c.personName,
                        values: [
                          for (final p in team)
                            if (f.assignees.contains(p.id)) p.id,
                        ],
                        onChanged: (v) =>
                            change((f) => f.assignees = v.toSet()),
                      ),
                      StudioTagInput<Label>(
                        labelText: w.labels,
                        hintText: w.anyLabel,
                        options: Label.values,
                        labelOf: w.labelName,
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
  }

  Future<void> filters() async {
    final draft = c.filters.copy();
    await formSheet<void>(
      title: w.filters,
      builder: (_) => StatefulBuilder(
        builder: (_, set) =>
            filterFields(draft, (edit) => set(() => edit(draft))),
      ),
      actions: (close) => [
        (
          label: w.reset,
          act: () {
            resetFilters();
            close();
          },
        ),
        (
          label: w.apply,
          act: () {
            c.filter((f) => f.take(draft));
            close();
          },
        ),
      ],
    );
  }
}

class _Keys extends StatelessWidget {
  const _Keys({required this.actions, this.litLast = false, this.anchor});
  final List<({String label, VoidCallback act})> actions;
  final bool litLast;

  /// Builds round the first key, given how to draw it doing an act of its
  /// own: Filters' popover on a wide window.
  final Widget Function(Widget Function(VoidCallback act) key)? anchor;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (ctx, b) {
      final t = StudioTheme.of(ctx);
      final share = (b.maxWidth - 6 * (actions.length - 1)) / actions.length;
      final stack = actions.any(
        (a) =>
            TextPainter.computeWidth(
                  text: TextSpan(text: a.label, style: t.textTheme.label),
                  textDirection: Directionality.of(ctx),
                  textScaler: MediaQuery.textScalerOf(ctx),
                ) +
                48 >
            share,
      );
      Widget keyOf(int i, String label, VoidCallback act) =>
          litLast && i == actions.length - 1
          ? StudioButton.lit(Text(label), onPressed: act)
          : StudioButton(Text(label), onPressed: act);
      final anchor = this.anchor;
      final keys = [
        for (final (i, a) in actions.indexed)
          if (i == 0 && anchor != null)
            anchor((act) => keyOf(i, a.label, act))
          else
            keyOf(i, a.label, a.act),
      ];
      return stack
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: keys,
            )
          : Row(
              spacing: 6,
              children: [for (final key in keys) Expanded(child: key)],
            );
    },
  );
}

/// Stands the empty detail pane's placeholder in the middle of the pane, both
/// ways, and scrolls it when the pane is shorter than it.
Widget _centred(Widget child) => LayoutBuilder(
  builder: (_, box) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: box.maxHeight),
      child: Center(child: child),
    ),
  ),
);

/// The Tasks table on Studio's own controller.
class _TaskTable extends StudioTableController<Task> with TaskRows {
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
class _TaskColumn extends StudioDataColumn<Task> {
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
