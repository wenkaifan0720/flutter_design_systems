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
                final sideBySide = PaneNotices.sideBySideAt(panes.maxWidth);
                return RawListDetail<String>(
                  selectedItem: c.draft?.task.id,
                  onSelectedItemChanged: (id) {
                    if (id == null) c.openTask(null);
                  },
                  listWidth: 454,
                  listBuilder: (_) =>
                      notices.list(sideBySide: sideBySide, child: taskList()),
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

  Widget taskList() {
    final rows = c.visible,
        selected = c.selected,
        matches = c.filters.active && c.data.tasks.isNotEmpty;
    return StudioScreen(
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
            Semantics(
              liveRegion: c.selecting,
              child: Text(
                c.selecting
                    ? w.selected(selected.length)
                    : w.totalTasks(rows.length),
                style: rack.textTheme.label.copyWith(color: rack.colors.legend),
              ),
            ),
            if (c.selecting) _selectionKeys(),
            // The status view is a pane of glass of its own: one pane, not
            // one set in a display.
            if (rows.isEmpty)
              StudioStatusView(
                title: Text(matches ? w.noMatches : w.noTasks),
                message: Text(matches ? w.searchHelp : w.allClear),
                actionLabel: stintText(matches ? w.reset : null),
                onAction: matches ? resetFilters : null,
              )
            else
              StudioDisplay(
                padding: EdgeInsets.zero,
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
                                        colors.indicator.withValues(alpha: .12),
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
                                      child: StudioListTile(
                                        title: Text(w.text(t.title)),
                                        subtitle: Text(
                                          '${c.projectName(t.project)}${w.dot}${w.shortDate(t.due).replaceAll(' ', '\u00a0')}',
                                        ),
                                        leading: c.selecting
                                            ? Icon(
                                                c.selected.contains(t.id)
                                                    ? LucideIcons.squareCheck
                                                    : LucideIcons.square,
                                                size: 18,
                                              )
                                            : StudioLamp(on: !t.done),
                                        showChevron: false,
                                        onTap: () => c.selecting
                                            ? c.toggleSelection(t.id)
                                            : open(t),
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
          ],
        ),
      ),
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

  Future<void> filters() async {
    final f = c.filters;
    var status = f.status,
        sort = f.sort,
        chosen = f.projects,
        people = f.assignees;
    await formSheet<void>(
      title: w.filters,
      builder: (sheet) => StatefulBuilder(
        builder: (_, change) => Column(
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
                  value: status,
                  items: [
                    for (final s in TaskStatus.values)
                      StudioSelectItem(value: s, label: w.statusName(s)),
                  ],
                  onChanged: (v) => change(() => status = v),
                ),
                StudioSelect(
                  labelText: w.sort,
                  value: sort,
                  items: [
                    for (final s in TaskSort.values)
                      StudioSelectItem(value: s, label: w.sortName(s)),
                  ],
                  onChanged: (v) => change(() => sort = v),
                ),
              ],
            ),
            StintColumns(
              minWidth: 180,
              spacing: 12,
              children: [
                StudioCheckboxGroup<String>(
                  labelText: w.project,
                  options: [for (final p in projects) p.id],
                  labelOf: c.projectName,
                  value: chosen,
                  onChanged: (v) => change(() => chosen = v),
                ),
                StudioCheckboxGroup<String>(
                  labelText: w.assignee,
                  options: [for (final p in team) p.id],
                  labelOf: c.personName,
                  value: people,
                  onChanged: (v) => change(() => people = v),
                ),
              ],
            ),
            _Keys(
              litLast: true,
              actions: [
                (
                  label: w.reset,
                  act: () {
                    resetFilters();
                    Navigator.pop(sheet);
                  },
                ),
                (
                  label: w.apply,
                  act: () {
                    c.filter((f) {
                      f.status = status;
                      f.sort = sort;
                      f.projects = chosen;
                      f.assignees = people;
                    });
                    Navigator.pop(sheet);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Keys extends StatelessWidget {
  const _Keys({required this.actions, this.litLast = false});
  final List<({String label, VoidCallback act})> actions;
  final bool litLast;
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
      final keys = [
        for (final (i, a) in actions.indexed)
          if (litLast && i == actions.length - 1)
            StudioButton.lit(Text(a.label), onPressed: a.act)
          else
            StudioButton(Text(a.label), onPressed: a.act),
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
