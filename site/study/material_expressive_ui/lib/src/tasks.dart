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
                // the pane it is about, never across the seam.
                final sideBySide = PaneNotices.sideBySideAt(panes.maxWidth);
                return RawListDetail<String>(
                  selectedItem: c.draft?.task.id,
                  onSelectedItemChanged: (id) {
                    if (id == null) c.openTask(null);
                  },
                  listWidth: 462,
                  listBuilder: (_) =>
                      notices.list(sideBySide: sideBySide, child: _taskList()),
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

  Widget _taskList() {
    final rows = c.visible, f = c.filters;
    return ExpressiveScaffold(
      topBar: ExpressiveAppBar(
        title: Text(w.tasks),
        actions: [
          icon(ExpressiveSymbols.refresh, w.refresh, c.refresh),
          commandKey,
        ],
      ),
      floating: c.selecting ? _selectionTools() : null,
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
              ExpressiveOutlinedButton(
                icon: Icon(ExpressiveSymbols.filterList),
                onPressed: _filters,
                child: Text(
                  f.count == 0
                      ? w.filters
                      : '${w.filters} (${w.number(f.count)})',
                ),
              ),
              ExpressiveTextButton(
                icon: Icon(ExpressiveSymbols.checklist),
                onPressed: () => c.toggleSelection(),
                child: Text(c.selecting ? w.stopSelecting : w.select),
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
                : ExpressiveListSection(
                    children: [for (final task in rows) _row(task)],
                  ),
          ),
        ],
      ),
    );
  }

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

  Future<void> _filters() async {
    final f = c.filters;
    var status = f.status,
        sort = f.sort,
        chosen = f.projects,
        people = f.assignees;
    await _raise<void>(
      context,
      cancel: w.cancel,
      (_, keys) => StatefulBuilder(
        builder: (_, set) => _Sheet(
          title: w.filters,
          children: [
            LayoutBuilder(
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
                        value: status,
                        options: [
                          for (final s in TaskStatus.values)
                            ExpressiveSelectOption(s, w.statusName(s)),
                        ],
                        onChanged: (v) => set(() => status = v),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: ExpressiveSelect(
                        labelText: w.sort,
                        value: sort,
                        options: [
                          for (final s in TaskSort.values)
                            ExpressiveSelectOption(s, w.sortName(s)),
                        ],
                        onChanged: (v) => set(() => sort = v),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: ExpressiveCheckboxGroup<String>(
                        labelText: w.project,
                        options: [for (final p in projects) p.id],
                        labelOf: c.projectName,
                        value: chosen,
                        onChanged: (v) => set(() => chosen = v),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: ExpressiveCheckboxGroup<String>(
                        labelText: w.assignee,
                        options: [for (final p in team) p.id],
                        labelOf: c.personName,
                        value: people,
                        onChanged: (v) => set(() => people = v),
                      ),
                    ),
                  ],
                );
              },
            ),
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
            c.filter((v) {
              v.status = status;
              v.sort = sort;
              v.projects = chosen;
              v.assignees = people;
            });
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
