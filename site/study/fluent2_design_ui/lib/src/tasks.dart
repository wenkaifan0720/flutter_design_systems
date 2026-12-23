part of '../stint_fluent2_design.dart';

extension _Tasks on _WorkspaceState {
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
        onGenerateRoute: (_) => Fluent2PageRoute<void>(
          builder: (_) => ListenableBuilder(
            listenable: c,
            builder: (ctx, _) => LayoutBuilder(
              builder: (_, panes) {
                // A table takes the whole width, and a task opens over it.
                final wide = PaneNotices.sideBySideAt(panes.maxWidth);
                final table = wide && c.taskLayout == TaskLayout.table;
                return RawListDetail<String>(
                  selectedItem: c.draft?.task.id,
                  onSelectedItemChanged: (id) {
                    if (id == null) c.openTask(null);
                  },
                  listWidth: 458,
                  sideBySide: wide && !table,
                  listBuilder: (_) => StintPane.list(
                    child: taskList(wide: wide, table: table),
                  ),
                  detailRouteBuilder: (build) =>
                      Fluent2PageRoute<void>(builder: build),
                  detailBuilder: (_, id) => StintPane.detail(
                    child: _Editor(key: ValueKey(id), studio: this, id: id),
                  ),
                  emptyDetailBuilder: (_) => Fluent2Scaffold(
                    topBar: Fluent2AppBar.none,
                    scroll: false,
                    body: _centred(
                      Visibility(
                        visible: c.hasRowToOpen,
                        child: Fluent2EmptyState(
                          title: Text(w.chooseTask),
                          body: Text(w.chooseTaskHelp),
                          icon: Icon(Fluent2Icons.documentText),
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
    c.filter((v) => v.reset());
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
  /// On a phone or a tablet New task floats at the list's foot; on a desk
  /// it is the primary key in the list's command row, as Fluent's command
  /// bars set it, where at a large text size it wraps rather than crowding
  /// the title.
  Widget taskList({required bool wide, required bool table}) => Stack(
    children: [
      Positioned.fill(child: _taskPage(wide, table)),
      if (!c.selecting && !wide)
        // On the rows' end edge, the page's gutter.
        PositionedDirectional(
          end: Fluent2Layout.gutter(context),
          bottom: 16,
          child: Fluent2FloatingActionButton(
            icon: Icon(Fluent2Icons.add),
            label: Text(w.newTask),
            onPressed: create,
          ),
        ),
    ],
  );

  Widget _taskPage(bool wide, bool table) {
    final tasks = c.visible;
    return Fluent2Scaffold(
      topBar: Fluent2AppBar(
        title: Text(w.tasks),
        actions: [
          icon(Fluent2Icons.arrowClockwise, w.refresh, c.refresh),
          commands,
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Fluent2SearchBox(
            hintText: w.titleOrId,
            semanticLabel: w.search,
            controller: search,
            onChanged: (q) => c.filter((f) => f.search = q),
            onClear: () => c.filter((f) => f.search = ''),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (wide)
                Fluent2Button(
                  appearance: Fluent2ButtonAppearance.primary,
                  icon: Icon(Fluent2Icons.add),
                  onPressed: c.selecting ? null : create,
                  child: Text(w.newTask),
                ),
              filtersKey(wide),
              Fluent2Button(
                appearance: Fluent2ButtonAppearance.subtle,
                icon: Icon(Fluent2Icons.taskListLtr),
                onPressed: () => c.toggleSelection(),
                child: Text(c.selecting ? w.stopSelecting : w.select),
              ),
            ],
          ),
          if (wide)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Fluent2SegmentedButton<TaskLayout>(
                semanticLabel: w.view,
                segments: [
                  for (final l in TaskLayout.values)
                    Fluent2ButtonSegment(l, w.layoutName(l)),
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
                  Fluent2Tag(
                    Text(a.label),
                    onDeleted: a.clear,
                    deleteLabel: w.remove(a.label),
                  ),
              ],
            ),
          if (c.selecting) _selectionBar(),
          data(
            () => tasks.isEmpty
                ? Fluent2EmptyState(
                    title: Text(c.data.tasks.isEmpty ? w.noTasks : w.noMatches),
                    body: Text(
                      c.data.tasks.isEmpty ? w.allClear : w.searchHelp,
                    ),
                    actionLabel: stintText(
                      c.data.tasks.isEmpty ? null : w.reset,
                    ),
                    onAction: c.data.tasks.isEmpty ? null : resetFilters,
                  )
                : table
                ? taskTable(tasks.length)
                : Fluent2ListGroup(
                    title: Text(w.totalTasks(tasks.length)),
                    children: [
                      for (final t in tasks)
                        StintWholeRow(
                          key: ValueKey(t.id),
                          child: Fluent2ListItem(
                            title: Text(w.text(t.title)),
                            subtitle: Text(
                              '${c.projectName(t.project)}${w.dot}${w.shortDate(t.due)}',
                            ),
                            leading: c.selecting
                                ? null
                                : Fluent2IconTile(
                                    Icon(Fluent2Icons.documentTextFilled),
                                    hue: _hue(t.project),
                                    size: 32,
                                  ),
                            checked: c.selecting
                                ? c.selected.contains(t.id)
                                : null,
                            onChanged: c.selecting
                                ? (_) => c.toggleSelection(t.id)
                                : null,
                            selected: c.draft?.task.id == t.id,
                            onTap: c.selecting ? null : () => open(t),
                            action: c.selecting
                                ? null
                                : actions({
                                    t.id,
                                  }, '${w.actions}${w.dot}${t.id}'),
                          ),
                        ),
                    ],
                  ),
          ),
          // Room under the last row for the floating key.
          if (!c.selecting && !wide) const SizedBox(height: 72),
        ],
      ),
    );
  }

  /// Whether every one of these tasks is done, so that the command reopens them.
  bool _allDone(Set<String> ids) =>
      ids.isNotEmpty &&
      c.data.tasks.where((t) => ids.contains(t.id)).every((t) => t.done);

  /// How many rows are picked, over the commands on them, which are off while
  /// none is.
  Widget _selectionBar() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              w.selected(c.selected.length),
              style: theme.body1.strong,
            ),
          ),
          Fluent2Button(
            appearance: Fluent2ButtonAppearance.subtle,
            onPressed: c.selectResults,
            child: Text(w.selectAll),
          ),
        ],
      ),
      Fluent2Toolbar(
        semanticLabel: w.actions,
        items: [
          for (final item in _items(c.selected))
            Fluent2ToolbarItem.button(
              icon: item.icon!,
              label: item.label,
              showLabel: true,
              onPressed: c.selected.isEmpty
                  ? null
                  : () => _act(item.value, c.selected),
            ),
        ],
      ),
    ],
  );

  List<Fluent2MenuItem<String>> _items(Set<String> ids) => [
    Fluent2MenuItem(
      'done',
      _allDone(ids) ? w.reopen : w.complete,
      icon: const Icon(Fluent2Icons.checkmarkCircle),
    ),
    Fluent2MenuItem('move', w.move, icon: const Icon(Fluent2Icons.folder)),
    Fluent2MenuItem(
      'delete',
      w.delete,
      icon: const Icon(Fluent2Icons.delete),
      danger: true,
    ),
  ];

  Widget actions(Set<String> ids, String name) => Builder(
    builder: (anchor) => icon(Fluent2Icons.moreHorizontal, name, () async {
      final act = await showFluent2Menu<String>(
        context,
        anchor: anchor,
        semanticLabel: name,
        items: _items(ids),
      );
      if (act != null && mounted) await _act(act, ids);
    }),
  );

  Future<void> _act(String act, Set<String> ids) async {
    if (ids.contains(c.draft?.task.id) && !await mayLeave()) return;
    if (!mounted) return;
    switch (act) {
      case 'done':
        c.changeTasks(ids, done: !_allDone(ids));
      case 'move':
        final dest = await showFluent2ActionSheet<String>(
          context,
          title: w.move,
          cancelLabel: w.cancel,
          actions: [
            for (final p in projects)
              Fluent2ActionSheetAction(
                p.id,
                w.text(p.name),
                icon: const Icon(Fluent2Icons.folder),
              ),
          ],
        );
        if (mounted && dest != null) c.changeTasks(ids, project: dest);
      case 'delete':
        final deleted = c.deleteTasks(ids);
        showFluent2Toast(
          context,
          w.deleted,
          actionLabel: w.undo,
          onAction: () => c.undoDelete(deleted),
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
      spacing: 12,
      children: [
        Text(w.totalTasks(count), style: theme.body1.strong),
        Fluent2DataGrid<Task>(
          controller: c.table,
          semanticLabel: w.tasks,
          selectable: c.selecting,
          onActivate: open,
          cell: c.table.text,
        ),
        if (c.table.pageCount > 1)
          Center(
            child: Fluent2Pagination(
              semanticLabel: w.pages,
              pages: c.table.pageCount,
              page: c.table.page + 1,
              onChanged: (p) => c.table.goToPage(p - 1),
            ),
          ),
      ],
    ),
  );

  /// Filters opens under its key on a wide window, beside the list it
  /// changes, and changes it as it goes; elsewhere a sheet, changed on Apply.
  Widget filtersKey(bool wide) {
    final f = c.filters;
    Widget key(VoidCallback onPressed) => Fluent2Button(
      icon: Icon(Fluent2Icons.filter),
      onPressed: onPressed,
      child: Text(
        f.count == 0 ? w.filters : '${w.filters} (${w.number(f.count)})',
      ),
    );
    if (!wide) return key(filters);
    return Fluent2Popover(
      semanticLabel: w.filters,
      width: 520,
      trigger: (_, toggle) => key(toggle),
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
                spacing: 12,
                children: [
                  filterFields(c.filters, c.filter, live: true),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Fluent2Button(
                      appearance: Fluent2ButtonAppearance.subtle,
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

  /// The fields of the filters [f]; [change] edits them, a sheet's copy or
  /// the list's own ([live]). People and labels each take several at once.
  Widget filterFields(
    TaskFilters f,
    void Function(void Function(TaskFilters) edit) change, {
    bool live = false,
  }) => Fluent2FormSection(
    children: [
      // A select's list would close the popover round it, so a popover
      // offers the same choices as radios, side by side.
      if (live)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            Expanded(
              child: Fluent2RadioGroup<TaskStatus>(
                label: Text(w.status),
                value: f.status,
                options: [
                  for (final n in TaskStatus.values)
                    Fluent2Radio(n, Text(w.statusName(n))),
                ],
                onChanged: (v) => change((f) => f.status = v),
              ),
            ),
            Expanded(
              child: Fluent2RadioGroup<TaskSort>(
                label: Text(w.sort),
                value: f.sort,
                options: [
                  for (final n in TaskSort.values)
                    Fluent2Radio(n, Text(w.sortName(n))),
                ],
                onChanged: (v) => change((f) => f.sort = v),
              ),
            ),
          ],
        )
      else ...[
        Fluent2FormField(
          labelText: w.status,
          child: Fluent2Select(
            value: f.status,
            options: [
              for (final n in TaskStatus.values)
                Fluent2Option(n, w.statusName(n)),
            ],
            onChanged: (v) => change((f) => f.status = v),
          ),
        ),
        Fluent2FormField(
          labelText: w.sort,
          child: Fluent2Select(
            value: f.sort,
            options: [
              for (final n in TaskSort.values) Fluent2Option(n, w.sortName(n)),
            ],
            onChanged: (v) => change((f) => f.sort = v),
          ),
        ),
      ],
      Fluent2CheckboxGroup<String>(
        labelText: w.project,
        options: [for (final p in projects) p.id],
        labelOf: c.projectName,
        value: f.projects,
        onChanged: (v) => change((f) => f.projects = v),
      ),
      live
          ? Fluent2CheckboxGroup<String>(
              labelText: w.assignee,
              options: [for (final p in team) p.id],
              labelOf: c.personName,
              value: f.assignees,
              onChanged: (v) => change((f) => f.assignees = v),
            )
          : Fluent2FormField(
              labelText: w.assignee,
              child: Fluent2MultiSelect<String>(
                semanticLabel: w.assignee,
                hintText: w.anyone,
                options: [
                  for (final p in team) Fluent2Option(p.id, c.personName(p.id)),
                ],
                selected: [
                  for (final p in team)
                    if (f.assignees.contains(p.id)) p.id,
                ],
                onChanged: (v) => change((f) => f.assignees = v.toSet()),
              ),
            ),
      live
          ? Fluent2CheckboxGroup<Label>(
              labelText: w.labels,
              options: Label.values,
              labelOf: w.labelName,
              value: f.labels,
              onChanged: (v) => change((f) => f.labels = v),
            )
          : Fluent2FormField(
              labelText: w.labels,
              child: Fluent2MultiSelect<Label>(
                semanticLabel: w.labels,
                hintText: w.anyLabel,
                options: [
                  for (final l in Label.values)
                    Fluent2Option(l, w.labelName(l)),
                ],
                selected: [
                  for (final l in Label.values)
                    if (f.labels.contains(l)) l,
                ],
                onChanged: (v) => change((f) => f.labels = v.toSet()),
              ),
            ),
    ],
  );

  Future<void> filters() async {
    final draft = c.filters.copy();
    await _drawer<void>(
      context,
      (ctx) => StatefulBuilder(
        builder: (ctx, set) => Fluent2Sheet(
          title: Text(w.filters),
          actions: [
            Fluent2Button(
              onPressed: () {
                resetFilters();
                Navigator.pop(ctx);
              },
              child: Text(w.reset),
            ),
            Fluent2Button(
              appearance: Fluent2ButtonAppearance.primary,
              onPressed: () {
                c.filter((f) => f.take(draft));
                Navigator.pop(ctx);
              },
              child: Text(w.apply),
            ),
          ],
          child: filterFields(draft, (edit) => set(() => edit(draft))),
        ),
      ),
      width: MediaQuery.textScalerOf(context).scale(1) > 1.3 ? 460 : 380,
    );
  }
}

Future<T?> _drawer<T>(
  BuildContext context,
  WidgetBuilder content, {
  double width = 480,
}) => MediaQuery.sizeOf(context).width >= 760
    ? showFluent2Sheet<T>(
        context,
        width: width,
        builder: (ctx, _) => content(ctx),
      )
    : showFluent2BottomSheet<T>(context, builder: content);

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
