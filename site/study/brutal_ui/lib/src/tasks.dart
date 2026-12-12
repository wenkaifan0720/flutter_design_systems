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
                // stands in the pane it is about, never across the seam.
                final sideBySide = PaneNotices.sideBySideAt(panes.maxWidth);
                return RawListDetail<String>(
                  selectedItem: c.draft?.task.id,
                  onSelectedItemChanged: (id) {
                    if (id == null) c.openTask(null);
                  },
                  listWidth: 484,
                  // Beside the detail the list closes on a rule, as the rail does.
                  listBuilder: (ctx) => notices.list(
                    sideBySide: sideBySide,
                    child:
                        RawWindowSizeClass.of(ctx).index >=
                            RawWindowSizeClass.expanded.index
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
                            child: taskList(),
                          )
                        : taskList(),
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

  Widget taskList() {
    final result = c.visible, f = c.filters;
    final filtered = c.data.tasks.isNotEmpty && f.active;
    return BrutalPullToRefresh(
      onRefresh: c.refresh,
      child: BrutalScreen(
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
                BrutalButton(
                  onPressed: filters,
                  child: Text(
                    f.count == 0
                        ? w.filters
                        : '${w.filters} (${w.number(f.count)})',
                  ),
                ),
                BrutalButton(
                  child: Text(c.selecting ? w.stopSelecting : w.select),
                  onPressed: () => c.toggleSelection(),
                ),
              ],
            ),
            if (c.selecting) ...[
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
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
                ],
              ),
              // Off until a row is picked.
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: BrutalButtonGroup(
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
              ),
            ],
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
                  : BrutalListGroup(
                      key: const ValueKey('task-rows'),
                      header: Text(w.totalTasks(result.length)),
                      children: [for (final t in result) row(t)],
                    ),
            ),
          ],
        ),
      ),
    );
  }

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
    final tile = BrutalListTile(
      title: Text(w.text(t.title)),
      subtitle: Text(
        '${c.projectName(t.project)}${w.dot}${w.shortDate(t.due)}',
      ),
      selected: c.selecting
          ? c.selected.contains(t.id)
          : c.draft?.task.id == t.id,
      onTap: () => c.selecting ? c.toggleSelection(t.id) : open(t),
      showChevron: false,
    );
    return ColoredBox(
      color: context.brutalTheme.colors.surface,
      child: Row(
        children: [
          Expanded(
            child: c.selecting
                ? tile
                : BrutalSwipeRow(
                    key: ValueKey(t.id),
                    startActions: [
                      BrutalSwipeAction(
                        label: Text(t.done ? w.reopen : w.complete),
                        icon: Icon(LucideIcons.check),
                        onPressed: () => change(
                          ids,
                          () => c.changeTasks(ids, done: !t.done),
                        ),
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
          ),
          if (c.selecting)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: BrutalCheckbox(
                value: c.selected.contains(t.id),
                semanticLabel: w.text(t.title),
                onChanged: (_) => c.toggleSelection(t.id),
              ),
            )
          else
            actionMenu(ids, '${w.actions}${w.dot}${t.id}'),
        ],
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

  Widget actionMenu(Set<String> ids, String label) => BrutalMenu(
    semanticLabel: label,
    alignEnd: true,
    builder: (_, toggle, _) => BrutalIconButton.plain(
      icon: const Icon(LucideIcons.ellipsis),
      tooltip: label,
      onPressed: toggle,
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

  Future<void> filters() async {
    final f = c.filters;
    var status = f.status,
        chosen = f.projects,
        people = f.assignees,
        sort = f.sort;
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
              StintColumns(
                minWidth: 180,
                spacing: 16,
                children: [
                  BrutalSelect(
                    labelText: w.status,
                    items: [
                      for (final s in TaskStatus.values)
                        BrutalSelectItem(
                          value: s,
                          label: Text(w.statusName(s)),
                        ),
                    ],
                    value: status,
                    onChanged: (v) => set(() => status = v),
                  ),
                  BrutalSelect(
                    labelText: w.sort,
                    items: [
                      for (final s in TaskSort.values)
                        BrutalSelectItem(value: s, label: Text(w.sortName(s))),
                    ],
                    value: sort,
                    onChanged: (v) => set(() => sort = v),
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
                    value: chosen,
                    onChanged: (v) => set(() => chosen = v),
                  ),
                  BrutalCheckboxGroup<String>(
                    labelText: w.assignee,
                    options: [for (final p in team) p.id],
                    labelOf: c.personName,
                    value: people,
                    onChanged: (v) => set(() => people = v),
                  ),
                ],
              ),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  BrutalButton.filled(
                    child: Text(w.apply),
                    onPressed: () {
                      c.filter((f) {
                        f.status = status;
                        f.projects = chosen;
                        f.assignees = people;
                        f.sort = sort;
                      });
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
