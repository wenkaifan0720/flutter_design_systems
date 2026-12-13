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
                final sideBySide = PaneNotices.sideBySideAt(panes.maxWidth);
                return RawListDetail<String>(
                  sideBySide: MediaQuery.sizeOf(ctx).width >= 1100,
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
                  listBuilder: (_) =>
                      notices.list(sideBySide: sideBySide, child: queueList()),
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

  Widget queueList() {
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
              TermButton(
                label: Text(
                  f.count == 0
                      ? w.filters
                      : '${w.filters} (${w.number(f.count)})',
                ),
                onPressed: filterQueue,
              ),
              TermButton(
                label: Text(c.selecting ? w.stopSelecting : w.select),
                onPressed: () => c.toggleSelection(),
              ),
              TermButton(label: Text(w.refresh), onPressed: c.refresh),
            ],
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
                : TermPane(
                    key: const ValueKey('task-rows'),
                    title: Text(w.totalTasks(list.length)),
                    padding: EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (i, t) in list.indexed) ...[
                          if (i > 0) const TermDivider(),
                          row(t),
                        ],
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget row(Task t) {
    final title = w.text(t.title),
        meta = '${c.projectName(t.project)}${w.dot}${w.shortDate(t.due)}';
    return _Line(
      name: title,
      meta: meta,
      mark: t.done ? '✓' : '·',
      titleCols: MediaQuery.sizeOf(context).width >= 1380 ? 30 : null,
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

  Future<void> filterQueue() async {
    final f = c.filters;
    var status = f.status,
        chosen = f.projects,
        people = f.assignees,
        sort = f.sort;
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: ctx.termGrid.lineHeight / 2,
            children: [
              TermSelect.inline(
                labelCols: 11,
                labelText: w.status,
                value: status,
                items: [
                  for (final s in TaskStatus.values)
                    TermSelectItem(value: s, label: w.statusName(s)),
                ],
                onChanged: (v) => set(() => status = v),
              ),
              TermSelect.inline(
                labelCols: 11,
                labelText: w.sort,
                value: sort,
                items: [
                  for (final s in TaskSort.values)
                    TermSelectItem(value: s, label: w.sortName(s)),
                ],
                onChanged: (v) => set(() => sort = v),
              ),
              StintColumns(
                minWidth: 180,
                spacing: ctx.termGrid.cellWidth,
                children: [
                  TermCheckboxGroup<String>(
                    labelText: w.project,
                    options: [for (final p in projects) p.id],
                    labelOf: c.projectName,
                    value: chosen,
                    onChanged: (v) => set(() => chosen = v),
                  ),
                  TermCheckboxGroup<String>(
                    labelText: w.assignee,
                    options: [for (final p in team) p.id],
                    labelOf: c.personName,
                    value: people,
                    onChanged: (v) => set(() => people = v),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || result == null) return;
    if (!result) {
      reset();
      return;
    }
    c.filter((f) {
      f.status = status;
      f.projects = chosen;
      f.assignees = people;
      f.sort = sort;
    });
  }
}
