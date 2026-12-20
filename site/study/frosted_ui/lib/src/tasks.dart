part of '../stint_frosted.dart';

extension _TaskPages on _WorkspaceState {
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
        onGenerateRoute: (settings) => PageRouteBuilder<void>(
          settings: settings,
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (_, _, _) => ListenableBuilder(
            listenable: c,
            builder: (_, _) => LayoutBuilder(
              builder: (_, panes) {
                // A table takes the whole width, and a task opens over it.
                final wide = PaneNotices.sideBySideAt(panes.maxWidth);
                final table = wide && c.taskLayout == TaskLayout.table;
                return RawListDetail<String>(
                  selectedItem: c.draft?.task.id,
                  onSelectedItemChanged: (id) {
                    if (id == null) c.openTask(null);
                  },
                  listWidth: 478,
                  sideBySide: wide && !table,
                  listBuilder: (_) => StintPane.list(
                    child: list(wide: wide, table: table),
                  ),
                  detailRouteBuilder: (builder) =>
                      FrostedPageRoute<void>(builder: builder),
                  detailBuilder: (_, id) => StintPane.detail(
                    child: LayoutBuilder(
                      builder: (_, b) => b.maxWidth < 96
                          ? const SizedBox.shrink()
                          : _Editor(key: ValueKey(id), host: this, id: id),
                    ),
                  ),
                  emptyDetailBuilder: (_) => FrostedScaffold(
                    lights: true,
                    topBar: FrostedAppBar.none,
                    scroll: false,
                    // The empty state is a pane of glass of its own: no card round it.
                    body: _centred(
                      SizedBox(
                        width: double.infinity,
                        child: Visibility(
                          visible: c.hasRowToOpen,
                          child: FrostedEmptyState(
                            title: Text(w.chooseTask),
                            body: Text(w.chooseTaskHelp),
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
  Widget list({required bool wide, required bool table}) {
    final rows = c.visible, ids = c.selected;
    return page(
      w.tasks,
      data(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            FrostedSearchField(
              hintText: w.titleOrId,
              labelText: w.search,
              clearLabel: w.clear,
              controller: search,
              // The field's own clear empties it (and says so through
              // onChanged): a button, where an onClear made it a link.
              onChanged: (v) => c.filter((f) => f.search = v),
            ),
            if (table)
              // A table's page is wide; the keys keep a list's width.
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 446),
                  child: filtersRow(wide),
                ),
              )
            else
              filtersRow(wide),
            if (wide)
              FrostedSegmentedButton<TaskLayout>(
                label: w.view,
                segments: [
                  for (final l in TaskLayout.values)
                    FrostedButtonSegment(l, Text(w.layoutName(l))),
                ],
                value: c.taskLayout,
                onChanged: show,
              ),
            // The filters that are on, each a chip that turns it off: the
            // count on the Filters key, spelled out.
            if (c.filters.count > 0)
              RawChipGroup(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final a in c.activeFilters)
                    FrostedChip(
                      Text(a.label),
                      onDeleted: a.clear,
                      deleteLabel: w.remove(a.label),
                    ),
                ],
              ),
            if (c.selecting)
              _selectionBar(ids)
            else
              Text(
                w.totalTasks(rows.length),
                style: glass.textTheme.labelMedium,
              ),
            // FrostedEmptyState is a glass face of its own: one face, not
            // one set in a card.
            if (rows.isEmpty)
              FrostedEmptyState(
                title: Text(
                  c.filters.active && c.data.tasks.isNotEmpty
                      ? w.noMatches
                      : w.noTasks,
                ),
                body: Text(
                  c.filters.active && c.data.tasks.isNotEmpty
                      ? w.searchHelp
                      : w.allClear,
                ),
                // Clearing filters can't help an empty workspace.
                actionLabel: stintText(
                  c.filters.active && c.data.tasks.isNotEmpty ? w.reset : null,
                ),
                onAction: c.filters.active && c.data.tasks.isNotEmpty
                    ? resetFilters
                    : null,
              )
            else if (table)
              taskTable()
            else
              FrostedCard(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final task in rows) ...[
                      // A rule between rows only: over the first it ran past
                      // the card's round top corners.
                      if (task != rows.first)
                        _Hairline(key: ValueKey('rule-${task.id}')),
                      // The row's end keeps the inset its start has, so the
                      // menu button and its focus ring stay inside the card.
                      // The menu stands on the row as its action: the chosen
                      // row's plate runs under it to the row's end.
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: _RecordRow(
                          title: w.text(task.title),
                          meta:
                              '${c.projectName(task.project)}${w.dot}${w.shortDate(task.due).replaceAll(' ', '\u00a0')}',
                          leading: c.selecting
                              ? Icon(
                                  ids.contains(task.id)
                                      ? LucideIcons.squareCheck
                                      : LucideIcons.square,
                                )
                              : projectMark(task.project),
                          selected:
                              ids.contains(task.id) ||
                              c.draft?.task.id == task.id,
                          onPressed: () => c.selecting
                              ? c.toggleSelection(task.id)
                              : open(task),
                          action: rowMenu({
                            task.id,
                          }, '${w.actions}${w.dot}${task.id}'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
      actions: [
        _IconAct(icon: LucideIcons.refreshCw, label: w.refresh, act: c.refresh),
        command,
      ],
      // A top bar holds two keys; New task stands at the list's foot, on
      // the page with no bar round it, as Reminders' New Reminder does: on
      // a footer's glass it left the bar two-thirds empty.
      floating: c.selecting
          ? null
          : FrostedButton.glass(
              icon: Icon(LucideIcons.plus),
              onPressed: create,
              child: Text(w.newTask),
            ),
    );
  }

  /// The list's keys: Filters, and Select (or, while selecting, Done and
  /// Select all). On a wide window Filters opens under the row, beside the
  /// list it changes, and changes it as it goes; elsewhere a sheet, changed
  /// on Apply.
  Widget filtersRow(bool wide) {
    Widget row(VoidCallback openFilters) => _Actions([
      if (!c.selecting)
        ('${w.filters} (${w.number(c.filters.count)})', openFilters),
      (c.selecting ? w.stopSelecting : w.select, () => c.toggleSelection()),
      if (c.selecting) (w.selectAll, c.selectResults),
    ]);
    if (!wide || c.selecting) return row(filters);
    return FrostedPopover(
      semanticLabel: w.filters,
      width: 520,
      builder: (_, controller, _) =>
          row(() => controller.isOpen ? controller.close() : controller.open()),
      content: Builder(
        builder: (ctx) => ConstrainedBox(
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
                spacing: 14,
                children: [
                  filterFields(c.filters, c.filter, live: true),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FrostedButton.glass(
                      onPressed: resetFilters,
                      child: Text(w.reset),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The tasks as a table: a press on a heading sorts, a row opens its task
  /// (or, while selecting, picks it), and done tasks come a page at a time
  /// under it.
  Widget taskTable() => ListenableBuilder(
    listenable: c.table,
    builder: (_, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        FrostedDataTable<Task>(
          controller: c.table,
          semanticLabel: w.tasks,
          selectable: c.selecting,
          onActivate: open,
          cellBuilder: (_, task, column) => Text(c.table.text(task, column)),
        ),
        if (c.table.pageCount > 1)
          Center(
            child: FrostedPagination(
              semanticLabel: w.pages,
              pageCount: c.table.pageCount,
              selectedIndex: c.table.page,
              onChanged: c.table.goToPage,
            ),
          ),
      ],
    ),
  );

  /// How many rows are picked, beside the commands on them, which are off
  /// while none is.
  Widget _selectionBar(Set<String> ids) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 12,
    runSpacing: 8,
    children: [
      Semantics(
        liveRegion: true,
        child: Text(w.selected(ids.length), style: glass.textTheme.labelMedium),
      ),
      FrostedButtonGroup(
        semanticLabel: w.actions,
        items: [
          for (final act in _acts(ids))
            FrostedButtonGroupItem(
              icon: Icon(act.glyph),
              label: Text(act.name),
              showLabel: false,
              onPressed: ids.isEmpty ? null : act.run,
            ),
        ],
      ),
    ],
  );

  /// What can be done to these tasks, in a row's menu and over the picked
  /// rows alike.
  List<({String name, IconData glyph, VoidCallback run})> _acts(
    Set<String> selection,
  ) {
    final ids = Set.of(selection);
    final done =
        ids.isNotEmpty &&
        c.data.tasks.where((t) => ids.contains(t.id)).every((t) => t.done);
    Future<void> act(VoidCallback perform) async {
      if (ids.contains(c.draft?.task.id) && !await mayLeave()) return;
      if (mounted) perform();
    }

    return [
      (
        name: done ? w.reopen : w.complete,
        glyph: LucideIcons.circleCheck,
        run: () => act(() => c.changeTasks(ids, done: !done)),
      ),
      (
        name: w.move,
        glyph: LucideIcons.folderInput,
        run: () => act(() async {
          final project = await FrostedSheet.show<String>(
            context,
            title: w.move,
            builder: (ctx) => [
              for (final p in projects)
                FrostedListTile(
                  title: Text(w.text(p.name)),
                  leading: projectMark(p.id),
                  onPressed: () => Navigator.pop(ctx, p.id),
                ),
            ],
          );
          if (mounted && project != null) {
            c.changeTasks(ids, project: project);
          }
        }),
      ),
      (
        name: w.delete,
        glyph: LucideIcons.trash2,
        run: () => act(() {
          final removed = c.deleteTasks(ids);
          FrostedToast.show(
            context,
            Text(w.deleted),
            actionLabel: Text(w.undo),
            onAction: () => c.undoDelete(removed),
          );
        }),
      ),
    ];
  }

  Widget rowMenu(Set<String> ids, String name) => Builder(
    builder: (anchor) => _IconAct(
      icon: LucideIcons.ellipsis,
      label: name,
      act: () async {
        final acts = _acts(ids);
        final chosen = await FrostedMenu.show<int>(
          anchor,
          semanticLabel: name,
          items: [
            for (final (i, act) in acts.indexed)
              FrostedMenuItem(i, Text(act.name)),
          ],
        );
        if (chosen != null && mounted) acts[chosen].run();
      },
    ),
  );

  /// The fields of the filters [f], two to a row where they fit; [change]
  /// edits them, a sheet's copy or the list's own ([live]). People and
  /// labels each take several at once.
  Widget filterFields(
    TaskFilters f,
    void Function(void Function(TaskFilters) edit) change, {
    bool live = false,
  }) => LayoutBuilder(
    builder: (ctx, box) {
      final paired =
          MediaQuery.sizeOf(ctx).width >= 600 &&
          box.maxWidth / MediaQuery.textScalerOf(ctx).scale(1) >= 350;
      const gap = 16.0;
      final width = paired ? (box.maxWidth - gap) / 2 : box.maxWidth;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          // A select's menu would close the popover round it, so a popover
          // offers the same choices as radios.
          if (live) ...[
            SizedBox(
              width: width,
              child: FrostedRadioGroup<TaskStatus>(
                labelText: w.status,
                value: f.status,
                options: [
                  for (final s in TaskStatus.values)
                    FrostedRadio(s, Text(w.statusName(s))),
                ],
                onChanged: (v) => change((f) => f.status = v),
              ),
            ),
            SizedBox(
              width: width,
              child: FrostedRadioGroup<TaskSort>(
                labelText: w.sort,
                value: f.sort,
                options: [
                  for (final s in TaskSort.values)
                    FrostedRadio(s, Text(w.sortName(s))),
                ],
                onChanged: (v) => change((f) => f.sort = v),
              ),
            ),
          ] else ...[
            SizedBox(
              width: width,
              child: FrostedSelect(
                labelText: w.status,
                value: f.status,
                options: [
                  for (final s in TaskStatus.values)
                    FrostedSelectOption(s, Text(w.statusName(s))),
                ],
                onChanged: (v) => change((f) => f.status = v),
              ),
            ),
            SizedBox(
              width: width,
              child: FrostedSelect(
                labelText: w.sort,
                value: f.sort,
                options: [
                  for (final s in TaskSort.values)
                    FrostedSelectOption(s, Text(w.sortName(s))),
                ],
                onChanged: (v) => change((f) => f.sort = v),
              ),
            ),
          ],
          SizedBox(
            width: width,
            child: FrostedCheckboxGroup<String>(
              labelText: w.project,
              options: [for (final p in projects) p.id],
              labelOf: c.projectName,
              value: f.projects,
              onChanged: (v) => change((f) => f.projects = v),
            ),
          ),
          SizedBox(
            width: width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: gap,
              children: [
                live
                    ? FrostedCheckboxGroup<String>(
                        labelText: w.assignee,
                        options: [for (final p in team) p.id],
                        labelOf: c.personName,
                        value: f.assignees,
                        onChanged: (v) => change((f) => f.assignees = v),
                      )
                    : FrostedMultiSelect<String>(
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
                live
                    ? FrostedCheckboxGroup<Label>(
                        labelText: w.labels,
                        options: Label.values,
                        labelOf: w.labelName,
                        value: f.labels,
                        onChanged: (v) => change((f) => f.labels = v),
                      )
                    : FrostedMultiSelect<Label>(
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
          ),
        ],
      );
    },
  );

  Future<void> filters() async {
    final draft = c.filters.copy();
    await FrostedSheet.show<void>(
      context,
      title: w.filters,
      builder: (sheet) => [
        StatefulBuilder(
          builder: (_, set) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              filterFields(draft, (edit) => set(() => edit(draft))),
              _Actions([
                (
                  w.reset,
                  () {
                    resetFilters();
                    Navigator.pop(sheet);
                  },
                ),
                (
                  w.apply,
                  () {
                    c.filter((f) => f.take(draft));
                    Navigator.pop(sheet);
                  },
                ),
              ], primaryLast: true),
            ],
          ),
        ),
      ],
    );
  }
}

class _Hairline extends StatelessWidget {
  const _Hairline({super.key});
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 1,
    child: ColoredBox(color: context.frostedTheme.colorScheme.border),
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
