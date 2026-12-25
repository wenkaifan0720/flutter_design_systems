part of '../stint_comic.dart';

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
        onGenerateRoute: (_) => ComicPageRoute<void>(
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
                  listWidth: 470,
                  sideBySide: wide && !table,
                  listBuilder: (_) => StintPane.list(
                    child: taskList(wide: wide, table: table),
                  ),
                  detailRouteBuilder: (builder) =>
                      ComicPageRoute<void>(builder: builder),
                  detailBuilder: (_, id) => StintPane.detail(
                    child: _Editor(key: ValueKey(id), studio: this, id: id),
                  ),
                  // The pane keeps its bar with no task open, so the header's rule
                  // runs the window's width; its panel stands only beside a row
                  // to open.
                  emptyDetailBuilder: (_) => ComicScaffold(
                    topBar: ComicAppBar(title: Text(w.taskDetail)),
                    scroll: false,
                    body: _centred(
                      Visibility(
                        visible: c.hasRowToOpen,
                        child: SizedBox(
                          width: double.infinity,
                          child: ComicPanel(
                            child: ComicEmptyState(
                              title: Text(w.chooseTask),
                              body: Text(w.chooseTaskHelp),
                            ),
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
    final rows = c.visible;
    return ComicScaffold(
      // The table's columns grow with their words, as far as the window goes.
      maxWidth:
          ComicScaffold.readableWidth *
          (table ? math.max(1, MediaQuery.textScalerOf(context).scale(1)) : 1),
      topBar: ComicAppBar(
        title: Text(w.tasks),
        actions: [
          icon(ComicGlyphs.plus, w.newTask, create),
          icon(ComicGlyphs.refresh, w.refresh, c.refresh),
          commands,
        ],
      ),
      body: ComicSections(
        children: [
          ComicPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                ComicSearchField(
                  name: w.search,
                  hintText: w.titleOrId,
                  clearLabel: w.clear,
                  controller: search,
                  onChanged: (v) => c.filter((f) => f.search = v),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 5,
                  children: [
                    filtersKey(wide),
                    // As wide as its words: a long pair takes a row, not two
                    // lines beside the Filters key.
                    ComicButton(
                      icon: Icon(ComicGlyphs.check),
                      style: const ComicStyle(
                        maximumSize: WidgetStatePropertyAll(Size.infinite),
                      ),
                      onPressed: () => c.toggleSelection(),
                      child: Text(c.selecting ? w.stopSelecting : w.select),
                    ),
                  ],
                ),
                if (wide)
                  ComicSegmentedButton<TaskLayout>(
                    semanticLabel: w.view,
                    segments: [
                      for (final l in TaskLayout.values)
                        ComicButtonSegment(l, w.layoutName(l)),
                    ],
                    value: c.taskLayout,
                    onChanged: show,
                  ),
                // The filters that are on, each a chip that turns it off: the
                // count on the Filters key, spelled out.
                if (c.filters.count > 0)
                  RawChipGroup(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final a in c.activeFilters)
                        ComicChip(
                          Text(a.label),
                          onDeleted: a.clear,
                          deleteButtonTooltipMessage: w.remove(a.label),
                        ),
                    ],
                  ),
                if (c.selecting) _selectionBar(),
              ],
            ),
          ),
          data(
            () => rows.isEmpty
                ? ComicPanel(
                    child: ComicEmptyState(
                      title: Text(
                        c.data.tasks.isEmpty ? w.noTasks : w.noMatches,
                      ),
                      body: Text(
                        c.data.tasks.isEmpty ? w.allClear : w.searchHelp,
                      ),
                      action: c.data.tasks.isEmpty
                          ? null
                          : ComicButton(
                              onPressed: resetFilters,
                              child: Text(w.reset),
                            ),
                    ),
                  )
                : table
                ? taskTable(rows.length)
                : ComicPanel(
                    caption: Text(w.totalTasks(rows.length)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (i, task) in rows.indexed)
                          // The list's own rows: a rule over each but the
                          // first, its words centred between the rules, as
                          // its key is.
                          KeyedSubtree(
                            key: ValueKey(task.id),
                            child: _InkRow(
                              title: w.text(task.title),
                              subtitle:
                                  '${c.projectName(task.project)}${w.dot}${w.shortDate(task.due)}',
                              semanticLabel:
                                  '${w.text(task.title)}, ${c.projectName(task.project)}${w.dot}${w.shortDate(task.due)}',
                              first: i == 0,
                              last: i == rows.length - 1,
                              chosen: c.selecting
                                  ? c.selected.contains(task.id)
                                  : c.draft?.task.id == task.id,
                              leading: c.selecting
                                  ? Icon(
                                      c.selected.contains(task.id)
                                          ? ComicGlyphs.circleCheck
                                          : ComicGlyphs.plus,
                                      color: t.colors.primaryText,
                                    )
                                  : null,
                              onPressed: c.selecting
                                  ? () => c.toggleSelection(task.id)
                                  : () => open(task),
                              // The row's key stands on its line, its own
                              // node, on the chosen row's fill.
                              action: c.selecting
                                  ? null
                                  : actions({
                                      task.id,
                                    }, '${w.actions}${w.dot}${task.id}'),
                            ),
                          ),
                      ],
                    ),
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
            child: Text(w.selected(c.selected.length)),
          ),
          ComicButton.text(
            onPressed: c.selectResults,
            child: Text(w.selectAll),
          ),
        ],
      ),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: ComicButtonGroup(
          semanticLabel: w.actions,
          items: [
            for (final item in _items(c.selected))
              ComicButtonGroupItem(
                item.label,
                icon: item.icon,
                iconOnly: true,
                onPressed: c.selected.isEmpty
                    ? null
                    : () => _act(item.value, c.selected),
              ),
          ],
        ),
      ),
    ],
  );

  List<ComicMenuItem<String>> _items(Set<String> ids) => [
    ComicMenuItem(
      'done',
      _allDone(ids) ? w.reopen : w.complete,
      icon: const Icon(ComicGlyphs.check),
    ),
    ComicMenuItem('move', w.move, icon: const Icon(LucideIcons.folder)),
    ComicMenuItem('delete', w.delete, icon: const Icon(ComicGlyphs.delete)),
  ];

  Widget actions(Set<String> ids, String name) => ComicMenuAnchor<String>(
    items: _items(ids),
    builder: (ctx, show) => icon(ComicGlyphs.more, name, show),
    onSelected: (act) => _act(act, ids),
  );

  Future<void> _act(String act, Set<String> ids) async {
    if (ids.contains(c.draft?.task.id) && !await mayLeave()) return;
    if (!mounted) return;
    switch (act) {
      case 'done':
        c.changeTasks(ids, done: !_allDone(ids));
      case 'move':
        final dest = await showComicActionSheet<String>(
          context,
          title: Text(w.move),
          cancelLabel: w.cancel,
          actions: [
            for (final p in projects)
              ComicSheetAction(w.text(p.name), value: p.id),
          ],
        );
        if (dest != null && mounted) c.changeTasks(ids, project: dest);
      case 'delete':
        final deleted = c.deleteTasks(ids);
        showComicSnackBar(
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
  Widget taskTable(int count) => ComicPanel(
    caption: Text(w.totalTasks(count)),
    child: ListenableBuilder(
      listenable: c.table,
      builder: (_, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          ComicDataTable<Task>(
            controller: c.table,
            selectable: c.selecting,
            onActivate: open,
            cellBuilder: (_, t, column) => Text(c.table.text(t, column)),
          ),
          if (c.table.pageCount > 1)
            Center(
              child: ComicPagination(
                semanticLabel: w.pages,
                pageCount: c.table.pageCount,
                page: c.table.page,
                onPageChanged: c.table.goToPage,
              ),
            ),
        ],
      ),
    ),
  );

  /// Filters opens under its key on a wide window, beside the list it
  /// changes, and changes it as it goes; elsewhere a panel, changed on Apply.
  Widget filtersKey(bool wide) {
    final f = c.filters;
    Widget key(VoidCallback onPressed) => ComicButton(
      onPressed: onPressed,
      child: Text(f.count == 0 ? w.filters : w.filtersKey(f.count)),
    );
    if (!wide) return key(filters);
    return ComicPopover(
      semanticLabel: w.filters,
      width: 520,
      anchorBuilder: (_, anchor) => key(anchor.toggle),
      builder: (ctx, close) => ConstrainedBox(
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
                  child: ComicButton.text(
                    onPressed: resetFilters,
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

  /// The fields of the filters [f]; [change] edits them, a panel's copy or
  /// the list's own. People and labels each take several at once. [live]:
  /// they stand in a popover, where a select's menu (a page of its own)
  /// would close it, so status and order are radios there.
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
          if (live) ...[
            SizedBox(
              width: width,
              child: ComicRadioGroup<TaskStatus>(
                labelText: w.status,
                groupValue: f.status,
                options: [
                  for (final n in TaskStatus.values)
                    ComicRadio(n, w.statusName(n)),
                ],
                onChanged: (v) => change((f) => f.status = v),
              ),
            ),
            SizedBox(
              width: width,
              child: ComicRadioGroup<TaskSort>(
                labelText: w.sort,
                groupValue: f.sort,
                options: [
                  for (final n in TaskSort.values) ComicRadio(n, w.sortName(n)),
                ],
                onChanged: (v) => change((f) => f.sort = v),
              ),
            ),
          ] else ...[
            SizedBox(
              width: width,
              child: MergeSemantics(
                child: ComicSelect(
                  labelText: w.status,
                  value: f.status,
                  options: [
                    for (final n in TaskStatus.values)
                      ComicSelectOption(n, w.statusName(n)),
                  ],
                  onChanged: (v) => change((f) => f.status = v),
                ),
              ),
            ),
            SizedBox(
              width: width,
              child: MergeSemantics(
                child: ComicSelect(
                  labelText: w.sort,
                  value: f.sort,
                  options: [
                    for (final n in TaskSort.values)
                      ComicSelectOption(n, w.sortName(n)),
                  ],
                  onChanged: (v) => change((f) => f.sort = v),
                ),
              ),
            ),
          ],
          SizedBox(
            width: width,
            child: ComicCheckboxGroup<String>(
              label: Text(w.project),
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
                    ? ComicCheckboxGroup<String>(
                        label: Text(w.assignee),
                        options: [for (final p in team) p.id],
                        labelOf: c.personName,
                        value: f.assignees,
                        onChanged: (v) => change((f) => f.assignees = v),
                      )
                    : ComicMultiSelect<String>(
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
                    ? ComicCheckboxGroup<Label>(
                        label: Text(w.labels),
                        options: Label.values,
                        labelOf: w.labelName,
                        value: f.labels,
                        onChanged: (v) => change((f) => f.labels = v),
                      )
                    : ComicMultiSelect<Label>(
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
    await _raise<void>(
      context,
      (ctx) => StatefulBuilder(
        builder: (ctx, set) => _Panel(
          title: w.filters,
          onClose: () => Navigator.pop(ctx),
          cancel: w.cancel,
          actions: [
            ComicButton(
              child: Text(w.reset),
              onPressed: () {
                resetFilters();
                Navigator.pop(ctx);
              },
            ),
            ComicButton.filled(
              child: Text(w.apply),
              onPressed: () {
                c.filter((f) => f.take(draft));
                Navigator.pop(ctx);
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

/// A short task sheet (Filters, Add entry): on a phone it rises from the
/// foot; from 600 px it stands in the middle of the window on its print, as
/// Sign out does, rather than hanging from the window's foot.
Future<T?> _raise<T>(BuildContext context, WidgetBuilder builder) =>
    MediaQuery.sizeOf(context).width < 600
    ? showComicBottomSheet<T>(context, builder: builder)
    : showComicDialog<T>(context, builder: builder);

/// The panel [_raise] shows: Comic's sheet on a phone, its dialog wider.
class _Panel extends StatelessWidget {
  const _Panel({
    required this.title,
    required this.onClose,
    required this.cancel,
    required this.actions,
    required this.child,
  });
  final String title;
  final VoidCallback onClose;

  /// The dialog's way out, where the sheet has its close.
  final String cancel;
  final List<Widget> actions;
  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery.sizeOf(context).width < 600
      ? ComicBottomSheet(
          title: Text(title),
          onClose: onClose,
          actions: actions,
          child: child,
        )
      : ComicDialog(
          title: Text(title),
          content: [child],
          actions: [
            ComicButton(onPressed: onClose, child: Text(cancel)),
            ...actions,
          ],
        );
}

/// A day to pick: Comic's date picker. On a phone it rises in the sheet,
/// whose width holds the month's seven 48 px columns; the picker's dialog is
/// narrower there and cut Sunday's column in half.
Future<DateTime?> _pickDay(
  BuildContext context, {
  required DateTime value,
  required String title,
  required String cancel,
}) {
  final first = DateTime(2020), last = DateTime(2040, 12, 31);
  if (MediaQuery.sizeOf(context).width >= 600) {
    return showComicDatePicker(
      context,
      value: value,
      firstDate: first,
      lastDate: last,
      currentDate: studyToday,
      title: title,
      cancelText: cancel,
    );
  }
  var picked = value;
  return showComicBottomSheet<DateTime>(
    context,
    builder: (sheet) => StatefulBuilder(
      builder: (sheet, set) => ComicBottomSheet(
        title: Text(title),
        onClose: () => Navigator.pop(sheet),
        actions: [
          ComicButton.filled(
            child: Text(ComicLocalizations.of(sheet).choose),
            onPressed: () => Navigator.pop(sheet, picked),
          ),
        ],
        child: ComicDatePicker(
          value: picked,
          firstDate: first,
          lastDate: last,
          currentDate: studyToday,
          onChanged: (day) => set(() => picked = day),
        ),
      ),
    ),
  );
}
