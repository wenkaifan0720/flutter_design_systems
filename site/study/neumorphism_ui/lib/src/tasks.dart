part of '../stint_neumorphism.dart';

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
                  listWidth: 476,
                  listBuilder: (_) => notices.list(
                    sideBySide: sideBySide,
                    child: taskList(wide: wide, table: table),
                  ),
                  detailRouteBuilder: (page) =>
                      NeumorphicPageRoute<void>(builder: page),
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
                  emptyDetailBuilder: (_) => NeumorphicScaffold(
                    scroll: false,
                    body: _centred(
                      SizedBox(
                        width: double.infinity,
                        child: Visibility(
                          visible: c.hasRowToOpen,
                          child: NeumorphicEmptyState(
                            title: Text(w.chooseTask),
                            body: Text(w.chooseTaskHelp),
                            icon: Icon(LucideIcons.clipboardList),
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
  Widget taskList({required bool wide, required bool table}) {
    final listWide = wide;
    final rows = c.visible;
    final matches = c.filters.active && c.data.tasks.isNotEmpty;
    final topBar = NeumorphicAppBar(
      title: StintTitle(w.tasks),
      actions: [
        NeumorphicIconButton(
          Icon(LucideIcons.refreshCw),
          semanticLabel: w.refresh,
          onPressed: c.refresh,
        ),
        command,
      ],
    );
    final controls = <Widget>[
      NeumorphicSearchField(
        hintText: w.search,
        controller: search,
        clearLabel: w.clear,
        onChanged: (v) => c.filter((f) => f.search = v),
      ),
      // A table's page is wide: its keys keep the list pane's measure.
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: table ? 380 : double.infinity),
          child: Builder(
            builder: (_) {
              List<Widget> keys({required bool wide}) => [
                if (!c.selecting) filtersKey(wide, popover: listWide),
                NeumorphicButton(
                  icon: Icon(LucideIcons.listChecks),
                  onPressed: () => c.toggleSelection(),
                  wide: wide,
                  child: Text(c.selecting ? w.stopSelecting : w.select),
                ),
                if (c.selecting)
                  NeumorphicButton(
                    onPressed: c.selectResults,
                    wide: wide,
                    child: Text(w.selectAll),
                  ),
              ];
              // Side by side while each key's words fit its half on one line,
              // measured on the keys at their own width.
              final shown = keys(wide: true), measured = keys(wide: false);
              return StintPair(
                first: shown.first,
                second: shown.last,
                measureFirst: measured.first,
                measureSecond: measured.last,
                spacing: 10,
                runSpacing: 6,
              );
            },
          ),
        ),
      ),
      if (wide)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: NeumorphicSegmentedButton<TaskLayout>(
            semanticLabel: w.view,
            segments: [
              for (final l in TaskLayout.values)
                NeumorphicButtonSegment(l, label: Text(w.layoutName(l))),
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
              NeumorphicChip(
                label: Text(a.label),
                onDeleted: a.clear,
                deleteLabel: w.remove(a.label),
              ),
          ],
        ),
      if (c.selecting) _selectionBar(),
    ];
    if (c.state != DataState.ready) {
      return NeumorphicScaffold(
        topBar: topBar,
        body: data(() => const SizedBox()),
      );
    }
    // An empty list stands in the same page as a full one, so the search
    // field the reader is typing in stays where it is (rebuilt elsewhere,
    // it would lose the keys on the web).
    final empty = [
      // The empty state is its own well: a raised card around it would
      // frame it twice.
      NeumorphicEmptyState(
        title: Text(matches ? w.noMatches : w.noTasks),
        body: Text(matches ? w.searchHelp : w.allClear),
        icon: Icon(matches ? LucideIcons.searchX : LucideIcons.clipboardList),
      ),
      // Under the well's centred words, centred with them.
      if (matches)
        Center(
          child: NeumorphicButton(
            onPressed: resetFilters,
            child: Text(w.reset),
          ),
        ),
    ];
    // The rows build as they scroll into view. The page keeps the
    // scaffold's own layout: its bar and sections 28 apart inside its inset,
    // on the 1264 measure, with the scroll bar only on a desk.
    final t = NeumorphicTheme.of(context);
    final inset = t.desk
        ? const EdgeInsets.fromLTRB(48, 40, 48, 56)
        : const EdgeInsets.fromLTRB(20, 16, 20, 32);
    // The page's head has room for two keys on a phone: New task stands at
    // the foot's end, over the rows, as a raised key the thumb reaches.
    return Stack(
      children: [
        NeumorphicScaffold(
          scroll: false,
          fullBleed: true,
          body: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(scrollbars: t.desk),
            child: LayoutBuilder(
              builder: (_, box) {
                final side = math.max(0.0, (box.maxWidth - 1264) / 2);
                return CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: inset.copyWith(
                        left: inset.left + side,
                        right: inset.right + side,
                        // Room under the last row for the New task key.
                        bottom: inset.bottom + (c.selecting ? 0 : 64),
                      ),
                      sliver: SliverMainAxisGroup(
                        slivers: [
                          SliverToBoxAdapter(
                            child: NeumorphicColumn(
                              gap: 28,
                              children: [
                                topBar,
                                NeumorphicSections(
                                  children: [
                                    ...controls,
                                    if (rows.isEmpty)
                                      ...empty
                                    else
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          Text(
                                            w.totalTasks(rows.length),
                                            style: plaster.textTheme.caption,
                                          ),
                                          const SizedBox(height: 12),
                                        ],
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (table && rows.isNotEmpty)
                            SliverToBoxAdapter(
                              child: NeumorphicDataTable<Task>(
                                semanticLabel: w.tasks,
                                controller: c.table,
                                cell: c.table.text,
                                selectable: c.selecting,
                                onActivate: open,
                              ),
                            )
                          else
                            SliverList.builder(
                              itemCount: rows.length,
                              itemBuilder: (_, i) => Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const NeumorphicDivider(space: 2),
                                  _taskRow(rows[i]),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        if (!c.selecting)
          PositionedDirectional(
            end: t.desk ? 48 : 20,
            bottom: t.desk ? 32 : 20,
            child: NeumorphicButton.filled(
              icon: Icon(LucideIcons.listPlus),
              onPressed: create,
              child: Text(w.newTask),
            ),
          ),
      ],
    );
  }

  /// How many rows are picked, over the commands on them, which are off while
  /// none is. Those the pane has no room for go under More.
  Widget _selectionBar() {
    final ids = c.selected, items = _items(ids);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(w.selected(ids.length), style: plaster.textTheme.title),
        ),
        NeumorphicToolbar(
          semanticLabel: w.actions,
          overflowBuilder: (_, hidden) => Builder(
            builder: (anchor) => NeumorphicTooltip(
              message: w.more,
              child: NeumorphicIconButton(
                const Icon(LucideIcons.ellipsis),
                semanticLabel: w.more,
                onPressed: ids.isEmpty
                    ? null
                    : () => _menu(anchor, [
                        for (final i in hidden) items[i],
                      ], Set.of(ids)),
              ),
            ),
          ),
          children: [
            for (final item in items)
              NeumorphicButton(
                icon: item.icon,
                isDestructiveAction: item.danger,
                onPressed: ids.isEmpty
                    ? null
                    : () => _act(item.value!, Set.of(ids)),
                child: item.label!,
              ),
          ],
        ),
      ],
    );
  }

  bool _allDone(Set<String> ids) =>
      ids.isNotEmpty &&
      c.data.tasks.where((t) => ids.contains(t.id)).every((t) => t.done);

  List<NeumorphicMenuItem<_TaskAction>> _items(Set<String> ids) => [
    NeumorphicMenuItem(
      _TaskAction.done,
      label: Text(_allDone(ids) ? w.reopen : w.complete),
      icon: const Icon(LucideIcons.check),
    ),
    NeumorphicMenuItem(
      _TaskAction.move,
      label: Text(w.move),
      icon: const Icon(LucideIcons.folder),
    ),
    NeumorphicMenuItem(
      _TaskAction.delete,
      label: Text(w.delete),
      icon: const Icon(LucideIcons.trash2),
      danger: true,
    ),
  ];

  // The menu key is the tile's action: a chosen row's band runs to the row's end
  // under it, and the key stays a button of its own.
  Widget _taskRow(Task t) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14),
    child: StintWholeRow(
      child: NeumorphicListTile(
        isFirst: true,
        title: Text(w.text(t.title)),
        subtitle: Text(
          '${c.projectName(t.project)}${w.dot}${w.shortDate(t.due)}',
        ),
        selected: c.selected.contains(t.id) || c.draft?.task.id == t.id,
        leading: Icon(
          c.selecting
              ? (c.selected.contains(t.id)
                    ? LucideIcons.squareCheck
                    : LucideIcons.square)
              : (t.done ? LucideIcons.circleCheck : LucideIcons.circle),
          size: 17,
        ),
        action: rowMenu({t.id}, '${w.actions}${w.dot}${t.id}'),
        onPressed: () => c.selecting ? c.toggleSelection(t.id) : open(t),
      ),
    ),
  );

  Widget rowMenu(Set<String> ids, String label) => Builder(
    builder: (anchor) => NeumorphicTooltip(
      message: label,
      child: NeumorphicIconButton(
        Icon(LucideIcons.ellipsis),
        semanticLabel: label,
        size: 38,
        onPressed: () => _menu(anchor, _items(ids), ids),
      ),
    ),
  );

  Future<void> _menu(
    BuildContext anchor,
    List<NeumorphicMenuItem<_TaskAction>> items,
    Set<String> ids,
  ) async {
    final box = anchor.findRenderObject() as RenderBox;
    final action = await showNeumorphicMenu<_TaskAction>(
      anchor,
      anchor: box.localToGlobal(Offset.zero) & box.size,
      label: w.actions,
      items: items,
    );
    if (action != null && mounted) await _act(action, ids);
  }

  Future<void> _act(_TaskAction action, Set<String> ids) async {
    if (ids.contains(c.draft?.task.id) && !await mayLeave()) return;
    if (!mounted) return;
    switch (action) {
      case _TaskAction.done:
        c.changeTasks(ids, done: !_allDone(ids));
      case _TaskAction.delete:
        final removed = c.deleteTasks(ids);
        showNeumorphicSnackBar(
          notices.forList(context),
          message: w.deleted,
          actionLabel: w.undo,
          onAction: () => c.undoDelete(removed),
        );
      case _TaskAction.move:
        final project = await showNeumorphicActionSheet<String>(
          context,
          title: w.move,
          actions: [
            for (final p in projects)
              NeumorphicActionSheetAction(p.id, label: Text(w.text(p.name))),
          ],
        );
        if (project != null && mounted) c.changeTasks(ids, project: project);
    }
  }

  /// Filters opens under its key on a wide window ([popover]), beside the
  /// list it changes, and changes it as it goes; elsewhere a sheet, changed
  /// on Apply. [wide]: the key spans its half of the row.
  Widget filtersKey(bool wide, {required bool popover}) {
    Widget key(VoidCallback onPressed) => NeumorphicButton(
      icon: Icon(LucideIcons.listFilter),
      onPressed: onPressed,
      wide: wide,
      child: Text('${w.filters} (${w.number(c.filters.count)})'),
    );
    if (!popover) return key(filters);
    return NeumorphicPopover(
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
                spacing: 16,
                children: [
                  filterFields(c.filters, c.filter, live: true),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: NeumorphicButton.text(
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

  /// The fields of the filters [f], two to a row where both fit; [change]
  /// edits them, a sheet's copy or the list's own. People and labels each
  /// take several at once. [live]: in the popover, where status and sort
  /// stand as radios, since a select's list would close the popover it
  /// opens from.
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
          SizedBox(
            width: width,
            child: live
                ? NeumorphicFieldset(
                    labelText: w.status,
                    children: [
                      NeumorphicRadioGroup<TaskStatus>(
                        semanticLabel: w.status,
                        options: [
                          for (final s in TaskStatus.values)
                            NeumorphicRadio(s, label: Text(w.statusName(s))),
                        ],
                        value: f.status,
                        onChanged: (v) => change((f) => f.status = v),
                      ),
                    ],
                  )
                : NeumorphicSelect(
                    labelText: w.status,
                    value: f.status,
                    options: [
                      for (final s in TaskStatus.values)
                        NeumorphicMenuItem(s, label: Text(w.statusName(s))),
                    ],
                    onChanged: (v) => change((f) => f.status = v),
                  ),
          ),
          SizedBox(
            width: width,
            child: live
                ? NeumorphicFieldset(
                    labelText: w.sort,
                    children: [
                      NeumorphicRadioGroup<TaskSort>(
                        semanticLabel: w.sort,
                        options: [
                          for (final s in TaskSort.values)
                            NeumorphicRadio(s, label: Text(w.sortName(s))),
                        ],
                        value: f.sort,
                        onChanged: (v) => change((f) => f.sort = v),
                      ),
                    ],
                  )
                : NeumorphicSelect(
                    labelText: w.sort,
                    value: f.sort,
                    options: [
                      for (final s in TaskSort.values)
                        NeumorphicMenuItem(s, label: Text(w.sortName(s))),
                    ],
                    onChanged: (v) => change((f) => f.sort = v),
                  ),
          ),
          SizedBox(
            width: width,
            child: NeumorphicCheckboxGroup<String>(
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
                    ? NeumorphicCheckboxGroup<String>(
                        labelText: w.assignee,
                        options: [for (final p in team) p.id],
                        labelOf: c.personName,
                        value: f.assignees,
                        onChanged: (v) => change((f) => f.assignees = v),
                      )
                    : NeumorphicMultiSelect<String>(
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
                    ? NeumorphicCheckboxGroup<Label>(
                        labelText: w.labels,
                        options: Label.values,
                        labelOf: w.labelName,
                        value: f.labels,
                        onChanged: (v) => change((f) => f.labels = v),
                      )
                    : NeumorphicMultiSelect<Label>(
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
    await showNeumorphicBottomSheet<void>(
      context,
      builder: (sheet) => StatefulBuilder(
        builder: (ctx, set) => NeumorphicBottomSheet(
          title: Text(w.filters),
          actions: [
            NeumorphicButton.text(
              child: Text(w.reset),
              onPressed: () {
                resetFilters();
                Navigator.pop(sheet);
              },
            ),
            NeumorphicButton.filled(
              child: Text(w.apply),
              onPressed: () {
                c.filter((f) => f.take(draft));
                Navigator.pop(sheet);
              },
            ),
          ],
          child: filterFields(draft, (edit) => set(() => edit(draft))),
        ),
      ),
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
