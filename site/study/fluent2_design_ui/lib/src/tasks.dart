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
            builder: (ctx, _) => RawListDetail<String>(
              selectedItem: c.draft?.task.id,
              onSelectedItemChanged: (id) {
                if (id == null) c.openTask(null);
              },
              listWidth: 458,
              listBuilder: (_) => taskList(),
              detailRouteBuilder: (build) =>
                  Fluent2PageRoute<void>(builder: build),
              detailBuilder: (_, id) =>
                  _Editor(key: ValueKey(id), studio: this, id: id),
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

  Widget taskList() {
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
              Fluent2Button(
                icon: Icon(Fluent2Icons.filter),
                onPressed: filters,
                child: Text(
                  c.filters.count == 0
                      ? w.filters
                      : '${w.filters} (${w.number(c.filters.count)})',
                ),
              ),
              Fluent2Button(
                appearance: Fluent2ButtonAppearance.subtle,
                icon: Icon(Fluent2Icons.taskListLtr),
                onPressed: () => c.toggleSelection(),
                child: Text(c.selecting ? w.stopSelecting : w.select),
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
                : Fluent2ListGroup(
                    title: Text(w.totalTasks(tasks.length)),
                    children: [
                      for (final t in tasks)
                        Fluent2ListItem(
                          key: ValueKey(t.id),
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
                              : actions({t.id}, '${w.actions}${w.dot}${t.id}'),
                        ),
                    ],
                  ),
          ),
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

  Future<void> filters() async {
    final f = c.filters;
    var status = f.status,
        sort = f.sort,
        chosen = f.projects,
        people = f.assignees;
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
                c.filter((f) {
                  f.status = status;
                  f.projects = chosen;
                  f.assignees = people;
                  f.sort = sort;
                });
                Navigator.pop(ctx);
              },
              child: Text(w.apply),
            ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              Fluent2FormField(
                labelText: w.status,
                child: Fluent2Select(
                  value: status,
                  options: [
                    for (final n in TaskStatus.values)
                      Fluent2Option(n, w.statusName(n)),
                  ],
                  onChanged: (v) => set(() => status = v),
                ),
              ),
              Fluent2FormField(
                labelText: w.sort,
                child: Fluent2Select(
                  value: sort,
                  options: [
                    for (final n in TaskSort.values)
                      Fluent2Option(n, w.sortName(n)),
                  ],
                  onChanged: (v) => set(() => sort = v),
                ),
              ),
              Fluent2CheckboxGroup<String>(
                labelText: w.project,
                options: [for (final p in projects) p.id],
                labelOf: c.projectName,
                value: chosen,
                onChanged: (v) => set(() => chosen = v),
              ),
              Fluent2CheckboxGroup<String>(
                labelText: w.assignee,
                options: [for (final p in team) p.id],
                labelOf: c.personName,
                value: people,
                onChanged: (v) => set(() => people = v),
              ),
            ],
          ),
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
