part of '../stint_material_expressive.dart';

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
        onGenerateRoute: (_) => ExpressivePageRoute<void>(
          builder: (_) => ListenableBuilder(
            listenable: c,
            builder: (context, _) => LayoutBuilder(
              builder: (_, panes) {
                // Side by side, each pane has a toaster of its own: a notice stands in
                // the pane it is about, never across the seam. A table takes the
                // whole width, and a task opens over it.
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
                  listBuilder: (_) => notices.list(
                    sideBySide: sideBySide,
                    child: _taskList(wide: wide, table: table),
                  ),
                  detailRouteBuilder: (build) =>
                      ExpressivePageRoute<void>(builder: build),
                  detailBuilder: (_, id) => notices.detail(
                    sideBySide: sideBySide,
                    child: _Editor(key: ValueKey(id), studio: this, id: id),
                  ),
                  emptyDetailBuilder: (_) => ExpressiveScaffold(
                    topBar: ExpressiveAppBar.none,
                    scroll: false,
                    body: _centred(
                      Visibility(
                        visible: c.hasRowToOpen,
                        child: ExpressiveEmptyState(
                          icon: Icon(ExpressiveSymbols.article),
                          title: Text(w.chooseTask),
                          body: Text(w.chooseTaskHelp),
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
  Future<void> _create() async {
    if (await mayLeave() && mounted) c.newTask();
  }

  /// A table opens tasks over it: an open one closes first.
  Future<void> _show(TaskLayout layout) async {
    if (layout == TaskLayout.table && c.draft != null) {
      if (!await mayLeave() || !mounted) return;
      c.openTask(null);
    }
    c.showLayout(layout);
  }

  /// [wide]: a window that takes a table; [table]: the tasks show as one.
  Widget _taskList({required bool wide, required bool table}) {
    final rows = c.visible;
    return ExpressiveScaffold(
      topBar: ExpressiveAppBar(
        title: Text(w.tasks),
        actions: [
          icon(ExpressiveSymbols.refresh, w.refresh, c.refresh),
          commandKey,
        ],
      ),
      floating: c.selecting
          ? _selectionTools()
          : ExpressiveFloatingActionButton.extended(
              icon: Icon(ExpressiveSymbols.add),
              label: Text(w.newTask),
              onPressed: _create,
            ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          ExpressiveSearchField(
            hintText: w.search,
            controller: search,
            onChanged: (query) => c.filter((filters) => filters.search = query),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _filtersKey(wide),
              ExpressiveTextButton(
                icon: Icon(ExpressiveSymbols.checklist),
                onPressed: () => c.toggleSelection(),
                child: Text(c.selecting ? w.stopSelecting : w.select),
              ),
              if (wide)
                ExpressiveSegmentedButton<TaskLayout>(
                  segments: [
                    for (final l in TaskLayout.values)
                      ExpressiveButtonSegment(l, Text(w.layoutName(l))),
                  ],
                  value: c.taskLayout,
                  onChanged: _show,
                ),
            ],
          ),
          if (c.selecting)
            _selectionBar()
          // No count over a list that failed to load or is loading.
          else if (c.state == DataState.ready)
            ExpressiveText(
              w.totalTasks(rows.length),
              role: ExpressiveTextRole.label,
              color: theme.colors.onSurfaceVariant,
            ),
          data(
            () => rows.isEmpty
                ? ExpressiveEmptyState(
                    icon: Icon(ExpressiveSymbols.inbox),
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
                ? _table()
                : ExpressiveListSection(
                    children: [for (final task in rows) _row(task)],
                  ),
          ),
        ],
      ),
    );
  }

  /// The tasks as a table: a press on a heading sorts, a row opens its task
  /// (or, while selecting, picks it), and done tasks come a page at a time.
  Widget _table() => ListenableBuilder(
    listenable: c.table,
    builder: (_, _) {
      final table = c.table;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          ExpressiveDataTable<Task>(
            controller: table,
            selectable: c.selecting,
            onActivate: open,
            columnFlex: const {
              'title': 4,
              'project': 2,
              'assignee': 2,
              'due': 2,
              'estimate': 2,
            },
            cellBuilder: (_, t, column) => Text(table.text(t, column)),
          ),
          if (table.pageCount > 1)
            Center(
              child: ExpressivePagination(
                page: table.page + 1,
                pageCount: table.pageCount,
                onChanged: (page) => table.goToPage(page - 1),
                semanticLabel: w.pages,
              ),
            ),
        ],
      );
    },
  );

  Widget _row(Task t) {
    final title = Text(w.text(t.title));
    final subtitle = Text(
      '${c.projectName(t.project)}${w.dot}${w.shortDate(t.due)}',
    );
    if (c.selecting) {
      final checked = c.selected.contains(t.id);
      return ExpressiveListTile.toggleable(
        key: ValueKey(t.id),
        value: checked,
        title: title,
        subtitle: subtitle,
        leading: ExpressiveIcon(
          checked
              ? ExpressiveSymbols.checkBox
              : ExpressiveSymbols.checkBoxOutlineBlank,
        ),
        onChanged: (_) => c.toggleSelection(t.id),
      );
    }
    // The ⋯ stands beside the row, not in its trailing slot: a pressable
    // row merges a control there into its own node, so on the web (whose
    // semantics tree takes the clicks) ⋯ opened the task, not its menu.
    return Row(
      key: ValueKey(t.id),
      children: [
        Expanded(
          child: ExpressiveListTile.selectable(
            selected: c.draft?.task.id == t.id,
            title: title,
            subtitle: subtitle,
            leading: ExpressiveAvatar(
              name: c.personName(t.assignee),
              size: ExpressiveAvatarSize.small,
            ),
            onTap: () => open(t),
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 8),
          child: _actions({t.id}, '${w.actions}${w.dot}${t.id}'),
        ),
      ],
    );
  }

  /// How many rows are picked; the commands on them float over the list's end.
  Widget _selectionBar() => Wrap(
    spacing: 8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Semantics(liveRegion: true, child: Text(w.selected(c.selected.length))),
      ExpressiveTextButton(
        onPressed: c.selectResults,
        child: Text(w.selectAll),
      ),
    ],
  );

  Widget _selectionTools() => ExpressiveFloatingToolbar(
    semanticLabel: w.actions,
    kind: ExpressiveToolbarKind.vibrant,
    children: [
      for (final act in _acts(c.selected))
        ExpressiveTooltip.plain(
          message: Text(act.name),
          child: ExpressiveIconButton(
            Icon(act.glyph),
            semanticLabel: act.name,
            onPressed: c.selected.isEmpty ? null : act.run,
          ),
        ),
    ],
  );

  /// What can be done to these tasks, in a row's menu and the selection's
  /// toolbar alike.
  List<({String name, IconData glyph, VoidCallback run})> _acts(
    Set<String> ids,
  ) {
    final done =
        ids.isNotEmpty &&
        c.data.tasks.where((t) => ids.contains(t.id)).every((t) => t.done);
    Future<void> act(VoidCallback perform) async {
      if (ids.contains(c.draft?.task.id) && !await mayLeave()) return;
      if (mounted) perform();
    }

    return [
      (
        name: done ? w.reopen : w.complete,
        glyph: ExpressiveSymbols.checkCircle,
        run: () => act(() => c.changeTasks(ids, done: !done)),
      ),
      (
        name: w.move,
        glyph: ExpressiveSymbols.folder,
        run: () async {
          final project = await _raise<String>(
            context,
            cancel: w.cancel,
            (ctx, _) => _Sheet(
              title: w.move,
              children: [
                ExpressiveListSection(
                  children: [
                    for (final p in projects)
                      ExpressiveListTile(
                        title: Text(w.text(p.name)),
                        leading: const ExpressiveIcon(ExpressiveSymbols.folder),
                        onTap: () => Navigator.pop(ctx, p.id),
                      ),
                  ],
                ),
              ],
            ),
          );
          if (project != null && mounted) {
            await act(() => c.changeTasks(ids, project: project));
          }
        },
      ),
      (
        name: w.delete,
        glyph: ExpressiveSymbols.delete,
        run: () => act(() {
          final deleted = c.deleteTasks(ids);
          showExpressiveSnackBar(
            notices.forList(context),
            w.deleted,
            actionLabel: w.undo,
            duration: ExpressiveSnackBarDuration.long,
            onAction: () => c.undoDelete(deleted),
          );
        }),
      ),
    ];
  }

  Widget _actions(Set<String> ids, String name) => ExpressiveMenu(
    label: name,
    builder: (ctx, menu) => icon(ExpressiveSymbols.moreVert, name, menu.open),
    entries: [
      for (final act in _acts(ids))
        ExpressiveMenuItem(
          Text(act.name),
          icon: Icon(act.glyph),
          onPressed: act.run,
        ),
    ],
  );

  /// Filters opens under its key on a wide window, beside the list it
  /// changes, and changes it as it goes; elsewhere a sheet (or a dialog),
  /// changed on Apply.
  Widget _filtersKey(bool wide) {
    final f = c.filters;
    Widget key(VoidCallback onPressed) => ExpressiveOutlinedButton(
      icon: Icon(ExpressiveSymbols.filterList),
      onPressed: onPressed,
      child: Text(
        f.count == 0 ? w.filters : '${w.filters} (${w.number(f.count)})',
      ),
    );
    if (!wide) return key(_filters);
    return ExpressivePopover(
      label: w.filters,
      builder: (_, popover) => key(popover.toggle),
      content: (_) => ListenableBuilder(
        listenable: c,
        builder: (_, _) => SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              _Heading(w.filters),
              _filterFields(c.filters, c.filter, live: true),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: ExpressiveTextButton(
                  onPressed: resetFilters,
                  child: Text(w.reset),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The fields of the filters [f]; [change] edits them, a sheet's copy or
  /// the list's own. People and labels each take several at once.
  Widget _filterFields(
    TaskFilters f,
    void Function(void Function(TaskFilters) edit) change, {
    bool live = false,
  }) => LayoutBuilder(
    builder: (ctx, box) {
      final paired =
          box.maxWidth / MediaQuery.textScalerOf(ctx).scale(1) >= 480;
      final gap = ExpressiveSpacing.s16;
      final width = paired ? (box.maxWidth - gap) / 2 : box.maxWidth;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          SizedBox(
            width: width,
            child: ExpressiveSelect(
              labelText: w.status,
              value: f.status,
              options: [
                for (final s in TaskStatus.values)
                  ExpressiveSelectOption(s, w.statusName(s)),
              ],
              onChanged: (v) => change((f) => f.status = v),
            ),
          ),
          SizedBox(
            width: width,
            child: ExpressiveSelect(
              labelText: w.sort,
              value: f.sort,
              options: [
                for (final s in TaskSort.values)
                  ExpressiveSelectOption(s, w.sortName(s)),
              ],
              onChanged: (v) => change((f) => f.sort = v),
            ),
          ),
          SizedBox(
            width: width,
            child: ExpressiveCheckboxGroup<String>(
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
                    ? ExpressiveCheckboxGroup<String>(
                        labelText: w.assignee,
                        options: [for (final p in team) p.id],
                        labelOf: c.personName,
                        value: f.assignees,
                        onChanged: (v) => change((f) => f.assignees = v),
                      )
                    : _labelled(
                        w.assignee,
                        ExpressiveMultiSelect<String>(
                          labelText: w.assignee,
                          hintText: w.anyone,
                          options: [
                            for (final p in team)
                              ExpressiveSelectOption(p.id, c.personName(p.id)),
                          ],
                          values: [
                            for (final p in team)
                              if (f.assignees.contains(p.id)) p.id,
                          ],
                          onChanged: (v) =>
                              change((f) => f.assignees = v.toSet()),
                        ),
                      ),
                live
                    ? ExpressiveCheckboxGroup<Label>(
                        labelText: w.labels,
                        options: Label.values,
                        labelOf: w.labelName,
                        value: f.labels,
                        onChanged: (v) => change((f) => f.labels = v),
                      )
                    : _labelled(
                        w.labels,
                        ExpressiveMultiSelect<Label>(
                          labelText: w.labels,
                          hintText: w.anyLabel,
                          options: [
                            for (final l in Label.values)
                              ExpressiveSelectOption(l, w.labelName(l)),
                          ],
                          values: [
                            for (final l in Label.values)
                              if (f.labels.contains(l)) l,
                          ],
                          onChanged: (v) => change((f) => f.labels = v.toSet()),
                        ),
                      ),
              ],
            ),
          ),
        ],
      );
    },
  );

  /// A field the kit draws without its name: the name over it, as a group of
  /// checks has; a screen reader hears the field's own.
  Widget _labelled(String name, Widget field) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      ExcludeSemantics(
        child: ExpressiveText(name, role: ExpressiveTextRole.label),
      ),
      field,
    ],
  );

  Future<void> _filters() async {
    final draft = c.filters.copy();
    await _raise<void>(
      context,
      cancel: w.cancel,
      (_, keys) => StatefulBuilder(
        builder: (_, set) => _Sheet(
          title: w.filters,
          children: [
            _filterFields(draft, (edit) => set(() => edit(draft))),
            ?keys,
          ],
        ),
      ),
      actions: (close) => [
        (
          label: w.reset,
          run: () {
            resetFilters();
            close();
          },
        ),
        (
          label: w.apply,
          run: () {
            c.filter((v) => v.take(draft));
            close();
          },
        ),
      ],
    );
  }
}

/// A short task's surface: a bottom sheet on a phone; from 600 px a dialog
/// in the middle of the window, not a phone sheet on the window's foot.
/// The dialog keeps the sheet's way out: its own [cancel] action (a sheet
/// is dragged or tapped away).
///
/// [actions] are the form's own, the main one last, each given `close`. A
/// dialog lists them with Cancel before the main one; a sheet is handed them
/// to set at the end of its form.
Future<T?> _raise<T>(
  BuildContext context,
  Widget Function(BuildContext context, Widget? keys) sheet, {
  required String cancel,
  List<({String label, VoidCallback run})> Function(
    void Function([T? result]) close,
  )?
  actions,
}) {
  if (!_wide(context)) {
    return showExpressiveBottomSheet<T>(
      context,
      skipPartiallyExpanded: true,
      builder: (ctx) {
        final own = actions?.call(([result]) => Navigator.pop(ctx, result));
        return sheet(
          ctx,
          own == null
              ? null
              : Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final key in own.reversed.skip(1))
                      ExpressiveTextButton(
                        onPressed: key.run,
                        child: Text(key.label),
                      ),
                    ExpressiveFilledButton(
                      onPressed: own.last.run,
                      child: Text(own.last.label),
                    ),
                  ],
                ),
        );
      },
    );
  }
  return showExpressiveDialog<T>(
    context: context,
    builder: (ctx) {
      final own =
          actions?.call(([result]) => Navigator.pop(ctx, result)) ?? const [];
      return ExpressiveDialog(
        content: SizedBox(width: 480, child: sheet(ctx, null)),
        actions: [
          for (final key in own.reversed.skip(1))
            ExpressiveDialogAction(
              Text(key.label),
              closesDialog: false,
              onPressed: key.run,
            ),
          ExpressiveDialogAction(Text(cancel)),
          if (own.isNotEmpty)
            ExpressiveDialogAction(
              Text(own.last.label),
              filled: true,
              closesDialog: false,
              onPressed: own.last.run,
            ),
        ],
      );
    },
  );
}

bool _wide(BuildContext context) => MediaQuery.sizeOf(context).width >= 600;

class _Sheet extends StatelessWidget {
  const _Sheet({required this.title, required this.children});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    primary: true,
    // In a dialog its own padding holds the content.
    padding: _wide(context)
        ? EdgeInsets.zero
        : const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [_Heading(title), ...children],
    ),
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
