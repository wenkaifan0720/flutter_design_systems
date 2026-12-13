part of '../stint_civic.dart';

enum _Action { status, move, delete }

extension _TasksService on _ServiceState {
  Widget taskService() => NavigatorPopHandler<void>(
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
                  final sideBySide = PaneNotices.sideBySideAt(panes.maxWidth);
                  return RawListDetail<String>(
                    selectedItem: c.draft?.task.id,
                    onSelectedItemChanged: (v) {
                      if (v == null) c.openTask(null);
                    },
                    // The page's margins take 80 of it: at 396 a row's title had
                    // about 250 and most wrapped beside a wider empty pane.
                    listWidth: 460,
                    sideBySide: !CivicLayout.isApp(
                      MediaQuery.sizeOf(ctx).width,
                    ),
                    listBuilder: (_) =>
                        notices.list(sideBySide: sideBySide, child: taskList()),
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

  Widget taskList() {
    final f = c.filters,
        results = c.visible,
        noMatches = f.active && c.data.tasks.isNotEmpty;
    return CivicPageBody(
      title: Text(w.tasks),
      children: [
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
            CivicLink(
              onPressed: filters,
              child: Text(
                f.count == 0
                    ? w.filters
                    : '${w.filters} (${w.number(f.count)})',
              ),
            ),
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
            ],
          ),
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
    return ColoredBox(
      color: selected
          ? context.civicTheme.secondaryFill
          : context.civicTheme.background,
      child: Row(
        children: [
          Expanded(
            child: CivicListRow(
              title: Text(title),
              subtitle: Text(desc),
              showChevron: false,
              showRule: false,
              selected: selected,
              semanticLabel:
                  '$title, ${c.projectName(t.project)}, ${w.shortDate(t.due)}',
              onTap: () => record(t),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 4),
            child: actionMenu({t.id}, '${w.actions}${w.dot}${t.id}'),
          ),
        ],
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

  Future<void> filters() async {
    final f = c.filters;
    var status = f.status,
        chosen = f.projects,
        people = f.assignees,
        order = f.sort;
    Widget form(StateSetter set) => Column(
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
              value: status,
              items: [
                for (final s in TaskStatus.values)
                  CivicSelectItem(value: s, label: w.statusName(s)),
              ],
              onChanged: (v) => set(() => status = v),
            ),
            CivicSelect(
              labelText: w.sort,
              value: order,
              items: [
                for (final s in TaskSort.values)
                  CivicSelectItem(value: s, label: w.sortName(s)),
              ],
              onChanged: (v) => set(() => order = v),
            ),
          ],
        ),
        StintColumns(
          minWidth: 180,
          spacing: 16,
          children: [
            CivicCheckboxGroup<String>(
              labelText: w.project,
              options: [for (final p in projects) p.id],
              labelOf: c.projectName,
              value: chosen,
              onChanged: (v) => set(() => chosen = v),
            ),
            CivicCheckboxGroup<String>(
              labelText: w.assignee,
              options: [for (final p in team) p.id],
              labelOf: c.personName,
              value: people,
              onChanged: (v) => set(() => people = v),
            ),
          ],
        ),
      ],
    );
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
    c.filter((f) {
      f.status = status;
      f.projects = chosen;
      f.assignees = people;
      f.sort = order;
    });
  }
}
