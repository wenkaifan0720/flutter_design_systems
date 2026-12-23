part of '../stint_appliance.dart';

extension _Jobs on _WorkspaceState {
  // The detail route belongs to this destination. The shell stays live when
  // the window crosses a breakpoint with a phone editor open.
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
        onGenerateRoute: (_) => _rootPage(
          (ctx) => ListenableBuilder(
            listenable: c,
            builder: (ctx, _) => _panes(ctx),
          ),
        ),
      ),
    ),
  );
  Widget _panes(BuildContext context) => LayoutBuilder(
    builder: (_, panes) {
      // Side by side, each pane has its own toaster: a notice
      // stands in the pane it is about, never across the seam. A table
      // takes the whole width, and a task opens over it.
      final wide = PaneNotices.sideBySideAt(panes.maxWidth);
      final table = wide && c.taskLayout == TaskLayout.table;
      final sideBySide = wide && !table;
      return RawListDetail<String>(
        sideBySide: sideBySide,
        selectedItem: c.draft?.task.id,
        onSelectedItemChanged: (id) {
          if (id == null) c.openTask(null);
        },
        listWidth: 458,
        listBuilder: (_) => notices.list(
          sideBySide: sideBySide,
          child: _list(wide: wide, table: table),
        ),
        detailRouteBuilder: (builder) =>
            AppliancePageRoute<void>(builder: builder),
        detailBuilder: (_, id) => notices.detail(
          sideBySide: sideBySide,
          child: LayoutBuilder(
            builder: (ctx, box) {
              // A route being transferred out of the narrow navigator can receive
              // an empty slot for a frame during a window resize.
              if (box.maxWidth < 96) return const SizedBox.shrink();
              return _TaskEditor(workspace: this, id: id);
            },
          ),
        ),
        // The pane keeps its bar with no task open, so the parting line runs
        // the window's width.
        emptyDetailBuilder: (_) => ApplianceScreen(
          topBar: ApplianceAppBar(title: Text(w.taskDetail)),
          scroll: false,
          body: _centred(
            Visibility(
              visible: c.hasRowToOpen,
              child: ApplianceEmptyState(
                title: Text(w.chooseTask),
                message: Text(w.chooseTaskHelp),
              ),
            ),
          ),
        ),
      );
    },
  );
  // A filter in force, with its remove key: a chip that doesn't latch. One
  // given `selected` with no `onSelected` is out of use, its words dimmed
  // beside a live remove key.
  Widget _filterChip(String label, VoidCallback remove) =>
      ApplianceChip(Text(label), onDeleted: remove, deleteLabel: w.clear);

  /// Opens a new task, once the open one may be left.
  Future<void> _create() async {
    if (await mayLeave() && mounted) c.newTask();
  }

  /// A table opens tasks over it: an open one closes first.
  Future<void> _show(TaskLayout layout) async {
    if (layout == TaskLayout.table && c.draft != null) {
      if (!await mayLeave() || !mounted) return;
      c.openTask(null);
    }
    c.showLayout(layout);
  }

  /// [wide]: a window that takes a table; [table]: the tasks show as one.
  Widget _list({required bool wide, required bool table}) {
    final f = c.filters, result = c.visible;
    final filtered = c.data.tasks.isNotEmpty && f.active;
    return ApplianceRefresh(
      onRefresh: c.refresh,
      child: ApplianceScreen(
        topBar: ApplianceAppBar(
          title: Text(w.tasks),
          actions: [
            keyButton(LucideIcons.plus, w.newTask, _create),
            keyButton(LucideIcons.refreshCw, w.refresh, c.refresh),
            commandKey,
          ],
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            ApplianceSearchField(
              controller: search,
              hintText: w.titleOrId,
              semanticLabel: w.search,
              clearLabel: w.clear,
              onChanged: (v) => c.filter((f) => f.search = v),
            ),
            // Wrapped, the view switch stands the bar's gap under the keys.
            Wrap(
              spacing: 8,
              runSpacing: 12,
              children: [
                _filtersKey(wide),
                ApplianceButton(
                  child: Text(c.selecting ? w.stopSelecting : w.select),
                  onPressed: () => c.toggleSelection(),
                ),
                if (wide)
                  ApplianceSegmentedButton<TaskLayout>(
                    semanticLabel: w.view,
                    segments: [
                      for (final l in TaskLayout.values)
                        ApplianceSegment(
                          value: l,
                          label: Text(w.layoutName(l)),
                        ),
                    ],
                    value: c.taskLayout,
                    onChanged: _show,
                  ),
              ],
            ),
            if (f.count > 0)
              RawChipGroup(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (f.status != TaskStatus.all)
                    _filterChip(
                      w.statusName(f.status),
                      () => c.filter((f) => f.status = TaskStatus.all),
                    ),
                  for (final id in f.projects)
                    _filterChip(
                      c.projectName(id),
                      () => c.filter(
                        (f) => f.projects = {...f.projects}..remove(id),
                      ),
                    ),
                  for (final id in f.assignees)
                    _filterChip(
                      c.personName(id),
                      () => c.filter(
                        (f) => f.assignees = {...f.assignees}..remove(id),
                      ),
                    ),
                  for (final label in f.labels)
                    _filterChip(
                      w.labelName(label),
                      () => c.filter(
                        (f) => f.labels = {...f.labels}..remove(label),
                      ),
                    ),
                ],
              ),
            if (c.selecting)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: ApplianceTag(Text(w.selected(c.selected.length))),
                  ),
                  // Off until a row is picked.
                  ApplianceToolbar(
                    semanticLabel: w.actions,
                    children: [
                      for (final act in _acts(c.selected))
                        keyButton(
                          act.glyph,
                          act.name,
                          c.selected.isEmpty ? null : act.run,
                        ),
                    ],
                  ),
                  ApplianceButton(
                    onPressed: c.selectResults,
                    child: Text(w.selectAll),
                  ),
                ],
              ),
            dataBody(
              () => result.isEmpty
                  ? ApplianceEmptyState(
                      title: Text(filtered ? w.noMatches : w.noTasks),
                      message: Text(filtered ? w.searchHelp : w.allClear),
                      action: filtered
                          ? ApplianceButton(
                              onPressed: _reset,
                              child: Text(w.reset),
                            )
                          : null,
                    )
                  : table
                  ? _table(result.length)
                  : ApplianceListGroup(
                      header: Text(w.totalTasks(result.length)),
                      children: [for (final task in result) _row(task)],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(Task t) {
    final ids = {t.id};
    return ApplianceContextMenu(
      entries: _items(ids),
      semanticLabel: w.actions,
      child: StintWholeRow(
        child: ApplianceListTile(
          title: Text(w.text(t.title)),
          subtitle: Text(
            '${c.projectName(t.project)}${w.dot}${w.shortDate(t.due)}',
          ),
          selected: c.selecting
              ? c.selected.contains(t.id)
              : c.draft?.task.id == t.id,
          leading: c.selecting
              ? ApplianceCheckbox(
                  value: c.selected.contains(t.id),
                  semanticLabel: w.text(t.title),
                  onChanged: (_) => c.toggleSelection(t.id),
                )
              : ApplianceAvatar(name: c.personName(t.assignee), size: 30),
          showChevron: false,
          // The ⋯ key stands inside the row's key, latched down with it when
          // the row is the open one, yet a key of its own.
          trailing: c.selecting ? null : StintRowKey(child: _menu(ids)),
          onTap: () => c.selecting ? c.toggleSelection(t.id) : open(t),
        ),
      ),
    );
  }

  Widget _menu(Set<String> ids) => ApplianceMenu(
    entries: _items(ids),
    semanticLabel: w.actions,
    builder: (_, anchor) => ApplianceIconButton(
      icon: const Icon(LucideIcons.ellipsis, size: 17),
      semanticLabel: '${w.actions}${w.dot}${ids.single}',
      onPressed: anchor.toggle,
    ),
  );
  List<RawMenuEntry> _items(Set<String> ids) => [
    for (final (i, act) in _acts(ids).indexed) ...[
      // Delete stands apart from the two that change a task.
      if (i == 2) const RawMenuEntry.divider(),
      RawMenuEntry(label: act.name, onPressed: act.run),
    ],
  ];

  /// What can be done to these tasks, in a row's menu and on the picked rows'
  /// toolbar alike.
  List<({String name, IconData glyph, VoidCallback run})> _acts(
    Set<String> ids,
  ) {
    final done =
        ids.isNotEmpty &&
        c.data.tasks.where((t) => ids.contains(t.id)).every((t) => t.done);
    return [
      (
        name: done ? w.reopen : w.complete,
        glyph: LucideIcons.circleCheck,
        run: () => _act(ids, () => c.changeTasks(ids, done: !done)),
      ),
      (name: w.move, glyph: LucideIcons.folder, run: () => _move(ids)),
      (
        name: w.delete,
        glyph: LucideIcons.trash2,
        run: () => _act(ids, () {
          final removed = c.deleteTasks(ids);
          showApplianceToast(
            notices.forList(context),
            w.deleted,
            actionLabel: w.undo,
            onAction: () => c.undoDelete(removed),
          );
        }),
      ),
    ];
  }

  Future<void> _act(Set<String> ids, VoidCallback apply) async {
    if (ids.contains(c.draft?.task.id) && !await mayLeave()) return;
    if (mounted) apply();
  }

  Future<void> _move(Set<String> ids) async {
    final project = await _raise<String>(
      context: context,
      title: w.move,
      cancel: w.cancel,
      builder: (ctx) => ApplianceListGroup(
        children: [
          for (final p in projects)
            ApplianceListTile(
              title: Text(w.text(p.name)),
              onTap: () => Navigator.pop(ctx, p.id),
            ),
        ],
      ),
    );
    if (project != null && mounted) {
      await _act(ids, () => c.changeTasks(ids, project: project));
    }
  }

  void _reset() {
    search.clear();
    c.filter((f) => f.reset());
  }

  /// The tasks as a table: a press on a heading sorts, a row opens its task
  /// (or, while selecting, picks it), and done tasks come a page at a time.
  Widget _table(int count) => ListenableBuilder(
    listenable: c.table,
    builder: (_, _) {
      final table = c.table;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(w.totalTasks(count)),
          ApplianceDataTable<Task>(
            controller: table,
            selectable: c.selecting,
            onActivate: open,
            cellText: table.text,
          ),
          if (table.pageCount > 1)
            Center(
              child: AppliancePagination(
                page: table.page + 1,
                pageCount: table.pageCount,
                onChanged: (page) => table.goToPage(page - 1),
                semanticLabel: w.pages,
              ),
            ),
        ],
      );
    },
  );

  /// Filters opens under its key on a wide window, beside the list it
  /// changes, and changes it as it goes; elsewhere a sheet (or a lid),
  /// changed on Apply.
  Widget _filtersKey(bool wide) {
    final f = c.filters;
    Widget key(VoidCallback onPressed) => ApplianceButton(
      icon: const Icon(LucideIcons.slidersHorizontal, size: 16),
      onPressed: onPressed,
      child: Text(
        f.count == 0 ? w.filters : '${w.filters} (${w.number(f.count)})',
      ),
    );
    if (!wide) return key(filterSheet);
    return AppliancePopover(
      semanticLabel: w.filters,
      width: 520,
      builder: (_, anchor) => key(anchor.toggle),
      content: (_, close) => ListenableBuilder(
        listenable: c,
        builder: (_, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            _filterFields(c.filters, c.filter, live: true),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: ApplianceButton.text(
                onPressed: _reset,
                child: Text(w.reset),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The fields of the filters [f]; [change] edits them, a sheet's copy or
  /// the list's own. People and labels each take several at once.
  Widget _filterFields(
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
          SizedBox(
            width: width,
            child: ApplianceSelect(
              labelText: w.status,
              value: f.status,
              items: [
                for (final s in TaskStatus.values)
                  ApplianceSelectItem(value: s, label: Text(w.statusName(s))),
              ],
              onChanged: (v) => change((f) => f.status = v),
            ),
          ),
          SizedBox(
            width: width,
            child: ApplianceSelect(
              labelText: w.sort,
              value: f.sort,
              items: [
                for (final s in TaskSort.values)
                  ApplianceSelectItem(value: s, label: Text(w.sortName(s))),
              ],
              onChanged: (v) => change((f) => f.sort = v),
            ),
          ),
          SizedBox(
            width: width,
            child: ApplianceCheckboxGroup<String>(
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
                    ? ApplianceCheckboxGroup<String>(
                        labelText: w.assignee,
                        options: [for (final p in team) p.id],
                        labelOf: c.personName,
                        value: f.assignees,
                        onChanged: (v) => change((f) => f.assignees = v),
                      )
                    : ApplianceTagInput<String>(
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
                    ? ApplianceCheckboxGroup<Label>(
                        labelText: w.labels,
                        options: Label.values,
                        labelOf: w.labelName,
                        value: f.labels,
                        onChanged: (v) => change((f) => f.labels = v),
                      )
                    : ApplianceTagInput<Label>(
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

  Future<void> filterSheet() async {
    final draft = c.filters.copy();
    await _raise<void>(
      context: context,
      title: w.filters,
      cancel: w.cancel,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) =>
            _filterFields(draft, (edit) => set(() => edit(draft))),
      ),
      actions: (close) => [
        ApplianceButton.text(
          child: Text(w.reset),
          onPressed: () {
            _reset();
            close();
          },
        ),
        ApplianceButton.filled(
          child: Text(w.apply),
          onPressed: () {
            c.filter((f) => f.take(draft));
            close();
          },
        ),
      ],
    );
  }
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

/// A short task sheet (Start a timer, Filters, Move, Add entry): on a phone
/// it rises from the foot as Appliance's sheet; from 600 px it is a lid in
/// the middle of the screen, as Sign out's is, rather than a phone sheet
/// running off the panel's foot. [actions] (the main
/// one last, each given `close`) stand at its end; a dialog adds Cancel before
/// the main one.
Future<T?> _raise<T>({
  required BuildContext context,
  required String title,
  required String cancel,
  required WidgetBuilder builder,
  List<Widget> Function(void Function([T? result]) close)? actions,
}) {
  if (MediaQuery.sizeOf(context).width < 600) {
    final root = Navigator.of(context, rootNavigator: true);
    return showApplianceBottomSheet<T>(
      context: context,
      title: Text(title),
      builder: builder,
      footer: actions?.call(([result]) => root.pop(result)) ?? const [],
    );
  }
  return showApplianceDialog<T>(
    context: context,
    builder: (ctx) {
      final own =
          actions?.call(([result]) => Navigator.pop(ctx, result)) ??
          const <Widget>[];
      return SingleChildScrollView(
        child: ApplianceDialog(
          title: Text(title),
          content: builder(ctx),
          actions: [
            if (own.length > 1) ...own.take(own.length - 1),
            ApplianceButton(
              child: Text(cancel),
              onPressed: () => Navigator.pop(ctx),
            ),
            if (own.isNotEmpty) own.last,
          ],
        ),
      );
    },
  );
}
