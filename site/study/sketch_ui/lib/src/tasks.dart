part of '../stint_sketch.dart';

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
        onGenerateRoute: (_) => _root(
          (ctx) => ListenableBuilder(
            listenable: c,
            builder: (ctx, _) => LayoutBuilder(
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
                  listWidth: 462,
                  listBuilder: (_) => notices.list(
                    sideBySide: sideBySide,
                    child: taskList(wide: wide, table: table),
                  ),
                  detailRouteBuilder: (builder) =>
                      SketchPageRoute<void>(builder: builder),
                  detailBuilder: (_, id) => notices.detail(
                    sideBySide: sideBySide,
                    child: LayoutBuilder(
                      builder: (ctx, box) => box.maxWidth < 96
                          ? const SizedBox.shrink()
                          : _Editor(key: ValueKey(id), studio: this, id: id),
                    ),
                  ),
                  // The pane keeps its bar with no task open, so the bar runs
                  // the window's width.
                  emptyDetailBuilder: (_) => SketchScreen(
                    topBar: SketchAppBar(title: Text(w.taskDetail)),
                    scroll: false,
                    body: _centred(
                      Visibility(
                        visible: c.hasRowToOpen,
                        child: SketchStatusView(
                          status: SketchStatus.empty,
                          icon: Icon(LucideIcons.clipboardList),
                          title: Text(w.chooseTask),
                          message: Text(w.chooseTaskHelp),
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

  void reset() {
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
    final f = c.filters, result = c.visible;
    final noMatches = c.data.tasks.isNotEmpty && f.active;
    final topBar = SketchAppBar(
      title: Text(w.tasks),
      actions: [
        glyphKey(LucideIcons.listPlus, w.newTask, create),
        glyphKey(LucideIcons.refreshCw, w.refresh, c.refresh),
        command,
      ],
    );
    Widget chip(String label, VoidCallback clear) => SketchChip(
      label: Text(label),
      selected: true,
      onSelected: (_) => clear(),
    );
    final controls = <Widget>[
      Semantics(
        label: w.search,
        child: SketchSearchField(
          controller: search,
          hintText: w.search,
          onChanged: (v) => c.filter((f) => f.search = v),
        ),
      ),
      // Side by side while each key's words fit its half on one line.
      StintPair(
        first: filtersKey(wide),
        second: SketchButton(
          icon: Icon(c.selecting ? LucideIcons.x : LucideIcons.squareCheck),
          onPressed: () => c.toggleSelection(),
          child: Text(c.selecting ? w.stopSelecting : w.select),
        ),
        spacing: SketchSpacing.small,
        runSpacing: SketchSpacing.small,
      ),
      if (wide)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: SketchSegmentedButton<TaskLayout>(
            semanticLabel: w.view,
            expand: false,
            segments: [
              for (final l in TaskLayout.values)
                SketchSegment(value: l, label: w.layoutName(l)),
            ],
            selected: {c.taskLayout},
            onSelectionChanged: (next) => show(next.first),
          ),
        ),
      if (f.count > 0)
        RawChipGroup(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (f.status != TaskStatus.all)
              chip(
                w.statusName(f.status),
                () => c.filter((f) => f.status = TaskStatus.all),
              ),
            for (final id in f.projects)
              chip(
                c.projectName(id),
                () => c.filter((f) => f.projects = f.projects.difference({id})),
              ),
            for (final id in f.assignees)
              chip(
                c.personName(id),
                () =>
                    c.filter((f) => f.assignees = f.assignees.difference({id})),
              ),
            for (final label in f.labels)
              chip(
                w.labelName(label),
                () => c.filter((f) => f.labels = f.labels.difference({label})),
              ),
          ],
        ),
      if (c.selecting) _selectionBar(),
    ];
    final empty = noMatches
        ? SketchStatusView(
            status: SketchStatus.empty,
            icon: Icon(LucideIcons.searchX),
            title: Text(w.noMatches),
            message: Text(w.searchHelp),
            actions: [SketchButton(onPressed: reset, child: Text(w.reset))],
          )
        : SketchStatusView(
            status: SketchStatus.empty,
            icon: Icon(LucideIcons.partyPopper),
            title: Text(w.noTasks),
            message: Text(w.allClear),
          );
    if (c.state != DataState.ready) {
      return SketchPullToRefresh(
        onRefresh: c.refresh,
        child: SketchScreen(
          topBar: topBar,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: SketchSpacing.regular,
            children: [...controls, dataBody(() => empty)],
          ),
        ),
      );
    }
    // The rows build as they scroll into view, straight on the paper with a
    // pencilled rule between them.
    return SketchPullToRefresh(
      onRefresh: c.refresh,
      child: SketchScreen(
        topBar: topBar,
        scroll: false,
        body: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: SketchSpacing.regular,
                children: [
                  ...controls,
                  // An empty list stands in the same page as a full one, so
                  // the search field the reader is typing in stays put
                  // (rebuilt elsewhere, it would lose the keys on the web).
                  if (result.isEmpty)
                    empty
                  else
                    SketchSectionHeader(Text(w.totalTasks(result.length))),
                ],
              ),
            ),
            if (table && result.isNotEmpty)
              SliverToBoxAdapter(
                child: SketchDataTable<Task>(
                  controller: tasksTable,
                  cell: tasksTable.textOf,
                  selectable: c.selecting,
                  onActivate: open,
                ),
              )
            else
              SliverList.builder(
                itemCount: result.length,
                itemBuilder: (_, i) => KeyedSubtree(
                  key: ValueKey('task-frame-row-${result[i].id}'),
                  child: _taskRow(result[i], i < result.length - 1),
                ),
              ),
            const SliverToBoxAdapter(
              child: SizedBox(height: SketchSpacing.large),
            ),
          ],
        ),
      ),
    );
  }

  /// How many rows are picked, over the commands on them, which are off while
  /// none is. Those the pane has no room for go under More.
  Widget _selectionBar() {
    final items = _items(c.selected);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SketchSpacing.small,
      children: [
        Wrap(
          spacing: SketchSpacing.small,
          runSpacing: SketchSpacing.small,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              liveRegion: true,
              child: SketchTag(
                label: Text(w.selected(c.selected.length)),
                tone: SketchTone.neutral,
              ),
            ),
            glyphKey(LucideIcons.listChecks, w.selectAll, c.selectResults),
          ],
        ),
        SketchToolbar(
          semanticLabel: w.actions,
          overflowBuilder: (_, hidden) => SketchMenu(
            semanticLabel: w.more,
            items: [for (final i in hidden) items[i]],
            builder: (_, toggle, _) => SketchIconButton(
              icon: const Icon(LucideIcons.ellipsis),
              semanticLabel: w.more,
              onPressed: toggle,
            ),
          ),
          children: [
            for (final item in items)
              SketchButton(
                icon: item.icon,
                isDestructiveAction: item.isDestructiveAction,
                onPressed: c.selected.isEmpty ? null : item.onPressed,
                child: Text(item.label),
              ),
          ],
        ),
      ],
    );
  }

  Widget _taskRow(Task t, bool rule) {
    final ids = {t.id};
    final selected = c.selecting
        ? c.selected.contains(t.id)
        : c.draft?.task.id == t.id;
    Widget tile = SketchListTile(
      leading: ExcludeSemantics(
        child: c.selecting
            ? _Lead(child: _CheckMark(value: selected))
            : _Avatar(id: t.assignee, name: c.personName(t.assignee)),
      ),
      // A task's name wraps rather than lose its end.
      title: Text(w.text(t.title), maxLines: 4),
      subtitle: Text(
        '${c.projectName(t.project)}${w.dot}${w.shortDate(t.due)}',
      ),
      selected: selected,
      // The actions key stands at the row's end, on the row, so the chosen
      // row's wash runs under it; a control there keeps its own node. A
      // chevron beside it would be a second sign for one row.
      trailing: c.selecting ? null : StintRowKey(child: actions(ids, t.id)),
      showChevron: false,
      // The rule stands on the row's foot, so the row's fill covers it.
      style: SketchStyle(
        padding: WidgetStatePropertyAll(
          EdgeInsets.fromLTRB(
            SketchSpacing.regular,
            SketchSpacing.small + 2,
            SketchSpacing.regular,
            SketchSpacing.small + 2 + (rule ? 1 : 0),
          ),
        ),
      ),
      onTap: () => c.selecting ? c.toggleSelection(t.id) : open(t),
    );
    if (c.selecting) {
      tile = MergeSemantics(
        child: Semantics(checked: selected, child: tile),
      );
    }
    final row = SketchSwipeRow(
      endActions: [
        SketchSwipeAction(
          label: t.done ? w.reopen : w.complete,
          onPressed: () => act(ids, () => c.changeTasks(ids, done: !t.done)),
        ),
        SketchSwipeAction(
          label: w.delete,
          isDestructiveAction: true,
          onPressed: () => remove(ids),
        ),
      ],
      child: StintWholeRow(child: tile),
    );
    if (!rule) return row;
    return Stack(
      children: [
        row,
        const Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: IgnorePointer(
            child: SketchDivider(indent: SketchSpacing.regular),
          ),
        ),
      ],
    );
  }

  List<SketchMenuItem> _items(Set<String> ids) {
    final done =
        ids.isNotEmpty &&
        c.data.tasks.where((t) => ids.contains(t.id)).every((t) => t.done);
    return [
      SketchMenuItem(
        label: done ? w.reopen : w.complete,
        icon: Icon(done ? LucideIcons.rotateCcw : LucideIcons.check),
        onPressed: () => act(ids, () => c.changeTasks(ids, done: !done)),
      ),
      SketchMenuItem(
        label: w.move,
        icon: Icon(LucideIcons.folderInput),
        onPressed: () => move(ids),
      ),
      // Delete is the loss: its row is printed in the danger ink.
      SketchMenuItem(
        label: w.delete,
        icon: Icon(LucideIcons.trash2),
        isDestructiveAction: true,
        onPressed: () => remove(ids),
      ),
    ];
  }

  Widget actions(Set<String> ids, String label) {
    final name = '${w.actions}${w.dot}$label';
    return SketchMenu(
      semanticLabel: w.actions,
      items: _items(ids),
      builder: (_, toggle, _) => SketchTooltip(
        message: name,
        child: SketchIconButton(
          icon: const Icon(LucideIcons.ellipsis),
          semanticLabel: name,
          onPressed: toggle,
        ),
      ),
    );
  }

  Future<void> act(Set<String> ids, VoidCallback change) async {
    if (ids.contains(c.draft?.task.id) && !await mayLeave()) return;
    if (mounted) change();
  }

  void remove(Set<String> ids) => act(ids, () {
    final removed = c.deleteTasks(ids);
    showSketchToast(
      notices.forList(context),
      w.deleted,
      actionLabel: w.undo,
      onAction: () => c.undoDelete(removed),
    );
  });

  Future<void> move(Set<String> ids) async {
    final project = await _raise<String>(
      context: context,
      cancel: w.cancel,
      title: w.move,
      builder: (ctx) => SketchListGroup(
        children: [
          for (final p in projects)
            SketchListTile(
              leading: _Lead(child: _ProjectMark(project: p.id)),
              title: Text(w.text(p.name)),
              onTap: () => Navigator.pop(ctx, p.id),
            ),
        ],
      ),
    );
    if (project != null && mounted) {
      await act(ids, () => c.changeTasks(ids, project: project));
    }
  }

  /// Filters opens under its key on a wide window, beside the list it
  /// changes, and changes it as it goes; elsewhere a window, changed on
  /// Apply.
  Widget filtersKey(bool wide) {
    final f = c.filters;
    Widget key(VoidCallback onPressed) => SketchButton(
      icon: const Icon(LucideIcons.listFilter),
      onPressed: onPressed,
      child: Text(
        f.count == 0 ? w.filters : '${w.filters} (${w.number(f.count)})',
      ),
    );
    if (!wide) return key(filterSheet);
    return SketchPopover(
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
              spacing: SketchSpacing.regular,
              children: [
                filterFields(c.filters, c.filter, live: true),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: SketchButton.text(
                    onPressed: reset,
                    child: Text(w.reset),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The fields of the filters [f], two to a row where both fit; [change]
  /// edits them, a window's copy or the list's own. People and labels each
  /// take several at once: [live], in the popover, as groups of checks,
  /// since a field's list would close the popover it opens from.
  Widget filterFields(
    TaskFilters f,
    void Function(void Function(TaskFilters) edit) change, {
    bool live = false,
  }) => LayoutBuilder(
    builder: (ctx, box) {
      final paired =
          MediaQuery.sizeOf(ctx).width >= 600 &&
          box.maxWidth / MediaQuery.textScalerOf(ctx).scale(1) >= 350;
      const gap = SketchSpacing.large;
      final width = paired ? (box.maxWidth - gap) / 2 : box.maxWidth;
      final project = SketchCheckboxGroup<String>(
        labelText: w.project,
        options: [for (final p in projects) p.id],
        labelOf: c.projectName,
        value: f.projects,
        onChanged: (v) => change((f) => f.projects = v),
      );
      return Wrap(
        spacing: gap,
        runSpacing: SketchSpacing.regular,
        children: [
          SizedBox(
            width: width,
            child: SketchSelect<TaskStatus>(
              labelText: w.status,
              value: f.status,
              items: [
                for (final s in TaskStatus.values)
                  SketchSelectItem(value: s, label: w.statusName(s)),
              ],
              onChanged: (v) => change((f) => f.status = v),
            ),
          ),
          SizedBox(
            width: width,
            child: SketchSelect<TaskSort>(
              labelText: w.sort,
              value: f.sort,
              items: [
                for (final s in TaskSort.values)
                  SketchSelectItem(value: s, label: w.sortName(s)),
              ],
              onChanged: (v) => change((f) => f.sort = v),
            ),
          ),
          if (live) ...[
            SizedBox(
              width: width,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: SketchSpacing.regular,
                children: [
                  project,
                  SketchCheckboxGroup<Label>(
                    labelText: w.labels,
                    options: Label.values,
                    labelOf: w.labelName,
                    value: f.labels,
                    onChanged: (v) => change((f) => f.labels = v),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: width,
              child: SketchCheckboxGroup<String>(
                labelText: w.assignee,
                options: [for (final p in team) p.id],
                labelOf: c.personName,
                value: f.assignees,
                onChanged: (v) => change((f) => f.assignees = v),
              ),
            ),
          ] else ...[
            SizedBox(width: width, child: project),
            SizedBox(
              width: width,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: SketchSpacing.regular,
                children: [
                  SketchTagInput<String>(
                    labelText: w.assignee,
                    hintText: w.anyone,
                    options: [for (final p in team) p.id],
                    displayStringForOption: c.personName,
                    values: [
                      for (final p in team)
                        if (f.assignees.contains(p.id)) p.id,
                    ],
                    onChanged: (v) => change((f) => f.assignees = v.toSet()),
                  ),
                  SketchTagInput<Label>(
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
        ],
      );
    },
  );

  Future<void> filterSheet() async {
    final draft = c.filters.copy();
    await _raise<void>(
      context: context,
      cancel: w.cancel,
      title: w.filters,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) =>
            filterFields(draft, (edit) => set(() => edit(draft))),
      ),
      actions: (close) => [
        SketchButton.text(
          onPressed: () {
            reset();
            close();
          },
          child: Text(w.reset),
        ),
        SketchButton.primary(
          onPressed: () {
            c.filter((f) => f.take(draft));
            close();
          },
          child: Text(w.apply),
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

/// A short task sheet (Filters, Move, Add entry): on a phone Sketch's
/// sheet from the foot of the screen; from 600 px a dialog in the middle of
/// the window, as Start a timer and Sign out are. [actions] (the main
/// one last, each given `close`) stand at its end; a dialog adds Cancel before
/// the main one.
Future<T?> _raise<T>({
  required BuildContext context,
  required String title,
  required String cancel,
  required WidgetBuilder builder,
  List<Widget> Function(void Function([T? result]) close)? actions,
}) {
  if (MediaQuery.sizeOf(context).width < _tabletWidth) {
    final root = Navigator.of(context, rootNavigator: true);
    return showSketchBottomSheet<T>(
      context: context,
      title: Text(title),
      builder: builder,
      footer: actions?.call(([result]) => root.pop(result)) ?? const [],
    );
  }
  return showSketchDialog<T>(
    context: context,
    builder: (ctx) {
      final own =
          actions?.call(([result]) => Navigator.pop(ctx, result)) ??
          const <Widget>[];
      return SketchDialog(
        title: Text(title),
        content: builder(ctx),
        actions: [
          if (own.length > 1) ...own.take(own.length - 1),
          SketchButton.text(
            onPressed: () => Navigator.pop(ctx),
            child: Text(cancel),
          ),
          if (own.isNotEmpty) own.last,
        ],
      );
    },
  );
}

/// The Tasks table on Sketch's own controller.
class _TaskTable extends SketchTableController<Task> with TaskRows {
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
class _TaskColumn extends SketchDataColumn<Task> {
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
