part of '../stint_carbon.dart';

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
                // A table takes the whole width, and a task opens over it.
                final wide = PaneNotices.sideBySideAt(panes.maxWidth);
                final table = wide && c.taskLayout == TaskLayout.table;
                final sideBySide = wide && !table;
                return RawListDetail<String>(
                  sideBySide: sideBySide,
                  selectedItem: c.draft?.task.id,
                  onSelectedItemChanged: (id) {
                    if (id == null) c.openTask(null);
                  },
                  listWidth: 462,
                  // Side by side, a hairline stands between the panes, as
                  // between Carbon's panels.
                  listBuilder: (_) => _Seam(
                    shown: sideBySide,
                    child: notices.list(
                      sideBySide: sideBySide,
                      child: taskList(wide: wide, table: table),
                    ),
                  ),
                  detailRouteBuilder: (builder) =>
                      CarbonPageRoute<void>(builder: builder),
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
                  emptyDetailBuilder: (_) => CarbonScreen(
                    topBar: CarbonAppBar(title: Text(w.taskDetail)),
                    scroll: false,
                    body: _centred(
                      Visibility(
                        visible: c.hasRowToOpen,
                        child: CarbonStatusView(
                          status: CarbonStatus.empty,
                          icon: Icon(CarbonIcons.task),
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
    final media = MediaQuery.of(context);
    final topBar = CarbonAppBar(
      // The pane's name stands on the page's margin, over the search field
      // and the keys under it.
      style: CarbonStyle(
        padding: WidgetStatePropertyAll(
          EdgeInsetsDirectional.only(
            start: CarbonSpacing.pageMargin(media.size.width),
            top: media.padding.top,
            // Its keys' glyphs end on the column's end, 16 in on a 48 key.
            end: CarbonSpacing.pageMargin(media.size.width) - 16,
          ),
        ),
      ),
      title: Text(w.tasks),
      actions: [
        glyphKey(CarbonIcons.add, w.newTask, create),
        glyphKey(CarbonIcons.renew, w.refresh, c.refresh),
        command,
      ],
    );
    Widget chip(String label, VoidCallback clear) => CarbonChip(
      label: Text(label),
      selected: true,
      onSelected: (_) => clear(),
    );
    final controls = <Widget>[
      Semantics(
        label: w.search,
        child: CarbonSearchField(
          controller: search,
          hintText: w.search,
          onChanged: (v) => c.filter((f) => f.search = v),
        ),
      ),
      // Side by side while each key's words fit its half on one line.
      StintPair(
        first: filtersKey(wide),
        second: CarbonButton(
          icon: Icon(
            c.selecting ? CarbonIcons.close : CarbonIcons.checkboxChecked,
          ),
          onPressed: () => c.toggleSelection(),
          child: Text(c.selecting ? w.stopSelecting : w.select),
        ),
        spacing: CarbonSpacing.spacing03,
        runSpacing: CarbonSpacing.spacing03,
      ),
      if (wide)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: CarbonSegmentedButton<TaskLayout>(
            semanticLabel: w.view,
            expand: false,
            segments: [
              for (final l in TaskLayout.values)
                CarbonSegment(value: l, label: w.layoutName(l)),
            ],
            selected: {c.taskLayout},
            onSelectionChanged: (s) => show(s.first),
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
        ? CarbonStatusView(
            status: CarbonStatus.empty,
            icon: Icon(CarbonIcons.search),
            title: Text(w.noMatches),
            message: Text(w.searchHelp),
            actions: [CarbonButton(onPressed: reset, child: Text(w.reset))],
          )
        : CarbonStatusView(
            status: CarbonStatus.empty,
            icon: Icon(CarbonIcons.checkmarkOutline),
            title: Text(w.noTasks),
            message: Text(w.allClear),
          );
    // A table pages its rows, so the page holds them all at once.
    if (c.state != DataState.ready || table) {
      return CarbonPullToRefresh(
        onRefresh: c.refresh,
        child: CarbonScreen(
          topBar: topBar,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CarbonSpacing.spacing05,
            children: [
              ...controls,
              if (c.state != DataState.ready)
                dataBody(() => empty)
              else if (result.isEmpty)
                empty
              else
                taskTable(result.length),
            ],
          ),
        ),
      );
    }
    // The rows build as they scroll into view, on the carbon with a hairline
    // between them, as a list group sets its rows.
    return CarbonPullToRefresh(
      onRefresh: c.refresh,
      child: CarbonScreen(
        topBar: topBar,
        scroll: false,
        body: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CarbonSpacing.spacing05,
                children: [
                  ...controls,
                  // An empty list stands in the same page as a full one, so
                  // the search field the reader is typing in stays put
                  // (rebuilt elsewhere, it would lose the keys on the web).
                  if (result.isEmpty)
                    empty
                  else
                    CarbonSectionHeader(Text(w.totalTasks(result.length))),
                ],
              ),
            ),
            SliverList.builder(
              itemCount: result.length,
              itemBuilder: (_, i) => KeyedSubtree(
                key: ValueKey('task-frame-row-${result[i].id}'),
                child: _taskRow(result[i], i < result.length - 1),
              ),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: CarbonSpacing.spacing06),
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
      spacing: CarbonSpacing.spacing03,
      children: [
        Wrap(
          spacing: CarbonSpacing.spacing03,
          runSpacing: CarbonSpacing.spacing03,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              liveRegion: true,
              child: CarbonTag(
                label: Text(w.selected(c.selected.length)),
                tone: CarbonTone.info,
              ),
            ),
            CarbonButton.text(
              onPressed: c.selectResults,
              child: Text(w.selectAll),
            ),
          ],
        ),
        CarbonToolbar(
          semanticLabel: w.actions,
          children: [
            for (final item in items)
              CarbonTooltip(
                message: item.label,
                child: CarbonIconButton(
                  icon: item.icon!,
                  semanticLabel: item.label,
                  onPressed: c.selected.isEmpty ? null : item.onPressed,
                ),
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
    Widget tile = CarbonListTile(
      leading: ExcludeSemantics(
        child: c.selecting
            ? _Lead(child: _CheckMark(value: selected))
            : _Avatar(
                id: t.assignee,
                name: c.personName(t.assignee),
                onChosen: selected,
              ),
      ),
      title: Text(w.text(t.title)),
      subtitle: Text(
        '${c.projectName(t.project)}${w.dot}${w.shortDate(t.due)}',
      ),
      selected: selected,
      onTap: () => c.selecting ? c.toggleSelection(t.id) : open(t),
    );
    if (c.selecting) {
      tile = MergeSemantics(
        child: Semantics(checked: selected, child: tile),
      );
    }
    final swipe = CarbonSwipeRow(
      endActions: [
        CarbonSwipeAction(
          label: t.done ? w.reopen : w.complete,
          onPressed: () => act(ids, () => c.changeTasks(ids, done: !t.done)),
        ),
        CarbonSwipeAction(
          label: w.delete,
          isDestructiveAction: true,
          onPressed: () => remove(ids),
        ),
      ],
      child: tile,
    );
    // A row with onTap is one button and takes in what it holds, so the
    // actions key stands beside it, its own node, inset from the page's end
    // as the avatar is from its start.
    final row = c.selecting
        ? swipe
        : ColoredBox(
            // The open task's row is chosen whole, its actions key included,
            // as Carbon's selected table row.
            color: selected
                ? CarbonTheme.of(context).colors
                      .layerSelectedAt(CarbonLayer.levelOf(context) + 1)
                : const Color(0x00000000),
            child: Row(
              children: [
                Expanded(child: swipe),
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: CarbonSpacing.spacing05,
                  ),
                  child: actions(ids, t.id),
                ),
              ],
            ),
          );
    if (!rule) return row;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: CarbonTheme.of(context).colors.borderSubtle01,
          ),
        ),
      ),
      child: row,
    );
  }

  List<CarbonMenuItem> _items(Set<String> ids) {
    final done =
        ids.isNotEmpty &&
        c.data.tasks.where((t) => ids.contains(t.id)).every((t) => t.done);
    return [
      CarbonMenuItem(
        label: done ? w.reopen : w.complete,
        icon: Icon(done ? CarbonIcons.reset : CarbonIcons.checkmark),
        onPressed: () => act(ids, () => c.changeTasks(ids, done: !done)),
      ),
      CarbonMenuItem(
        label: w.move,
        icon: Icon(CarbonIcons.folderMoveTo),
        onPressed: () => move(ids),
      ),
      // Delete is the loss: its row is printed in the danger ink.
      CarbonMenuItem(
        label: w.delete,
        icon: Icon(CarbonIcons.trashCan),
        isDestructiveAction: true,
        onPressed: () => remove(ids),
      ),
    ];
  }

  Widget actions(Set<String> ids, String label) {
    final name = '${w.actions}${w.dot}$label';
    return CarbonMenu(
      semanticLabel: w.actions,
      items: _items(ids),
      builder: (_, toggle, _) => CarbonTooltip(
        message: name,
        child: CarbonIconButton(
          icon: const Icon(CarbonIcons.overflowMenuHorizontal),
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
    showCarbonToast(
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
      builder: (ctx) => CarbonListGroup(
        children: [
          for (final p in projects)
            CarbonListTile(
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

  /// The tasks as a table: a press on a heading sorts, a row opens its task
  /// (or, while selecting, picks it), and done tasks come a page at a time.
  Widget taskTable(int count) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      CarbonSectionHeader(Text(w.totalTasks(count))),
      CarbonDataTable<Task>(
        controller: tasksTable,
        selectable: c.selecting,
        onActivate: open,
        cell: tasksTable.textOf,
      ),
    ],
  );

  /// Filters opens under its key on a wide window, beside the list it
  /// changes, and changes it as it goes; elsewhere a sheet, changed on Apply.
  Widget filtersKey(bool wide) {
    final f = c.filters;
    Widget key(VoidCallback onPressed) => CarbonButton(
      icon: const Icon(CarbonIcons.filter),
      onPressed: onPressed,
      child: Text(
        f.count == 0 ? w.filters : '${w.filters} (${w.number(f.count)})',
      ),
    );
    if (!wide) return key(filterSheet);
    return CarbonPopover(
      semanticLabel: w.filters,
      width: 520,
      builder: (_, toggle, _) => key(toggle),
      // Carbon's card takes its content's height under the caret, so the
      // content keeps to half the window and scrolls past it.
      content: (ctx, close) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(ctx).height / 2,
        ),
        child: ListenableBuilder(
          listenable: c,
          builder: (_, _) => SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CarbonSpacing.spacing05,
              children: [
                filterFields(c.filters, c.filter, live: true),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: CarbonButton.text(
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

  /// The fields of the filters [f]; [change] edits them, a sheet's copy or
  /// the list's own. People and labels each take several at once.
  Widget filterFields(
    TaskFilters f,
    void Function(void Function(TaskFilters) edit) change, {
    bool live = false,
  }) => LayoutBuilder(
    builder: (ctx, box) {
      final paired =
          MediaQuery.sizeOf(ctx).width >= 600 &&
          box.maxWidth / MediaQuery.textScalerOf(ctx).scale(1) >= 350;
      const gap = CarbonSpacing.spacing06;
      final width = paired ? (box.maxWidth - gap) / 2 : box.maxWidth;
      return Wrap(
        spacing: gap,
        runSpacing: CarbonSpacing.spacing05,
        children: [
          SizedBox(
            width: width,
            child: CarbonSelect<TaskStatus>(
              labelText: w.status,
              value: f.status,
              items: [
                for (final s in TaskStatus.values)
                  CarbonSelectItem(value: s, label: w.statusName(s)),
              ],
              onChanged: (v) => change((f) => f.status = v),
            ),
          ),
          SizedBox(
            width: width,
            child: CarbonSelect<TaskSort>(
              labelText: w.sort,
              value: f.sort,
              items: [
                for (final s in TaskSort.values)
                  CarbonSelectItem(value: s, label: w.sortName(s)),
              ],
              onChanged: (v) => change((f) => f.sort = v),
            ),
          ),
          SizedBox(
            width: width,
            child: CarbonCheckboxOptions<String>(
              legendText: w.project,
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
              spacing: CarbonSpacing.spacing05,
              children: [
                live
                    ? CarbonCheckboxOptions<String>(
                        legendText: w.assignee,
                        options: [for (final p in team) p.id],
                        labelOf: c.personName,
                        value: f.assignees,
                        onChanged: (v) => change((f) => f.assignees = v),
                      )
                    : CarbonTagInput<String>(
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
                    ? CarbonCheckboxOptions<Label>(
                        legendText: w.labels,
                        options: Label.values,
                        labelOf: w.labelName,
                        value: f.labels,
                        onChanged: (v) => change((f) => f.labels = v),
                      )
                    : CarbonTagInput<Label>(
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
      cancel: w.cancel,
      title: w.filters,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, change) =>
            filterFields(draft, (edit) => change(() => edit(draft))),
      ),
      actions: (close) => [
        CarbonButton.text(
          onPressed: () {
            reset();
            close();
          },
          child: Text(w.reset),
        ),
        CarbonButton.primary(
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

/// The Tasks table on Carbon's own controller.
class _TaskTable extends CarbonTableController<Task> with TaskRows {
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
class _TaskColumn extends CarbonDataColumn<Task> {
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

/// A short task sheet (Filters, Move, Add entry): on a phone Carbon's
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
    return showCarbonBottomSheet<T>(
      context: context,
      title: Text(title),
      builder: builder,
      footer: actions?.call(([result]) => root.pop(result)) ?? const [],
    );
  }
  return showCarbonDialog<T>(
    context: context,
    builder: (ctx) {
      final own =
          actions?.call(([result]) => Navigator.pop(ctx, result)) ??
          const <Widget>[];
      return CarbonDialog(
        title: Text(title),
        content: builder(ctx),
        actions: [
          if (own.length > 1) ...own.take(own.length - 1),
          CarbonButton.text(
            onPressed: () => Navigator.pop(ctx),
            child: Text(cancel),
          ),
          if (own.isNotEmpty) own.last,
        ],
      );
    },
  );
}

/// [child] with a hairline at its end when [shown]: the seam between a
/// list and its detail side by side.
class _Seam extends StatelessWidget {
  const _Seam({required this.shown, required this.child});

  final bool shown;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    position: DecorationPosition.foreground,
    decoration: BoxDecoration(
      border: shown
          ? BorderDirectional(
              end: BorderSide(
                color: CarbonTheme.of(context).colors.borderSubtle01,
              ),
            )
          : null,
    ),
    child: child,
  );
}
