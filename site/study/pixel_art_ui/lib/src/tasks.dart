part of '../stint_pixel_art.dart';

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
        onGenerateRoute: (_) => PageRouteBuilder<void>(
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (ctx, _, _) => ListenableBuilder(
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
                  listWidth: grid.art(232),
                  listBuilder: (_) => notices.list(
                    sideBySide: sideBySide,
                    child: _Seam(
                      shown: sideBySide,
                      child: taskList(wide: wide, table: table),
                    ),
                  ),
                  detailRouteBuilder: (builder) =>
                      PixelPageRoute<void>(builder: builder),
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
                  emptyDetailBuilder: (_) => screen(
                    w.taskDetail,
                    _centred(
                      Visibility(
                        visible: c.hasRowToOpen,
                        child: PixelStatusView(
                          icon: PixelIcons.file,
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
    final barKeys = [
      glyphKey(PixelIcons.add, w.newTask, create, flat: true),
      glyphKey(PixelIcons.refresh, w.refresh, c.refresh, flat: true),
      command,
    ];
    final controls = <Widget>[
      PixelSearchField(
        controller: search,
        hintText: w.titleOrId,
        semanticLabel: w.search,
        onChanged: (v) => c.filter((f) => f.search = v),
      ),
      // Side by side while each key's words fit its half on one line.
      StintPair(
        first: filtersKey(wide),
        second: PixelButton(
          icon: PixelIcon(c.selecting ? PixelIcons.close : PixelIcons.success),
          onPressed: () => c.toggleSelection(),
          child: Text(c.selecting ? w.stopSelecting : w.select),
        ),
        spacing: grid.art(4),
        runSpacing: grid.art(3),
      ),
      if (wide)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: PixelSegmentedButton<TaskLayout>(
            semanticLabel: w.view,
            options: [
              for (final l in TaskLayout.values)
                PixelToggleOption(value: l, label: w.layoutName(l)),
            ],
            value: c.taskLayout,
            onChanged: show,
          ),
        ),
      if (f.count > 0)
        RawChipGroup(
          spacing: grid.art(4),
          runSpacing: grid.art(4),
          children: [
            if (f.status != TaskStatus.all)
              PixelChip(
                label: Text(w.statusName(f.status)),
                selected: true,
                onSelected: (_) => c.filter((f) => f.status = TaskStatus.all),
              ),
            for (final id in f.projects)
              PixelChip(
                label: Text(c.projectName(id)),
                selected: true,
                onSelected: (_) =>
                    c.filter((f) => f.projects = {...f.projects}..remove(id)),
              ),
            for (final id in f.assignees)
              PixelChip(
                label: Text(c.personName(id)),
                selected: true,
                onSelected: (_) =>
                    c.filter((f) => f.assignees = {...f.assignees}..remove(id)),
              ),
            for (final label in f.labels)
              PixelChip(
                label: Text(w.labelName(label)),
                selected: true,
                onSelected: (_) =>
                    c.filter((f) => f.labels = {...f.labels}..remove(label)),
              ),
          ],
        ),
      if (c.selecting)
        Wrap(
          spacing: grid.art(4),
          runSpacing: grid.art(3),
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            PixelBadge(
              label: w.selected(c.selected.length),
              tone: PixelBadgeTone.info,
            ),
            PixelToolbar(
              semanticLabel: w.actions,
              children: [
                glyphKey(
                  PixelIcons.tasks,
                  w.selectAll,
                  c.selectResults,
                  flat: true,
                ),
                for (final act in acts(c.selected))
                  glyphKey(
                    act.glyph,
                    act.label,
                    c.selected.isEmpty ? null : act.run,
                    flat: true,
                  ),
              ],
            ),
          ],
        ),
    ];
    final empty = PixelStatusView(
      icon: noMatches ? PixelIcons.search : PixelIcons.success,
      title: Text(noMatches ? w.noMatches : w.noTasks),
      message: Text(noMatches ? w.searchHelp : w.allClear),
      actions: [
        if (noMatches) PixelButton(onPressed: reset, child: Text(w.reset)),
      ],
    );
    Widget column(List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0) const PixelGapY(5),
          child,
        ],
      ],
    );
    if (c.state != DataState.ready) {
      return screen(
        w.tasks,
        actions: barKeys,
        PixelRefreshIndicator(
          onRefresh: c.refresh,
          child: scrolled(
            (_) => column([...controls, dataBody(() => empty)]),
            measure: _reading,
          ),
        ),
      );
    }
    // The rows build as they scroll into view, each its band of one window
    // that runs the whole list: the window's corners round the first and
    // last, a dotted rule between the rest.
    return screen(
      w.tasks,
      actions: barKeys,
      PixelRefreshIndicator(
        onRefresh: c.refresh,
        child: LayoutBuilder(
          builder: (_, box) {
            final room = math.max(
              0,
              math.min(
                grid.floor(box.maxWidth) - 2 * margin,
                // A table runs the pane's width.
                table ? grid.floor(box.maxWidth) : _reading,
              ),
            );
            return CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverPadding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    grid.art(margin),
                    grid.art(phone ? 4 : margin),
                    box.maxWidth - grid.art(margin + room),
                    grid.art(phone ? 8 : margin) +
                        MediaQuery.paddingOf(context).bottom,
                  ),
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      SliverToBoxAdapter(
                        // An empty list stands in the same page as a full
                        // one, so the search field the reader is typing in
                        // stays put (rebuilt elsewhere, it would lose the
                        // keys on the web).
                        child: column([
                          ...controls,
                          if (result.isEmpty)
                            empty
                          else
                            _SectionHead(w.totalTasks(result.length)),
                        ]),
                      ),
                      if (table && result.isNotEmpty)
                        SliverToBoxAdapter(child: taskTable())
                      else
                        SliverList.builder(
                          itemCount: result.length,
                          itemBuilder: (_, i) => _Band(
                            key: ValueKey('task-well-row-${result[i].id}'),
                            first: i == 0,
                            last: i == result.length - 1,
                            child: _taskRow(result[i]),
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
    );
  }

  Widget _taskRow(Task t) {
    final ids = {t.id};
    final selected = c.selecting
        ? c.selected.contains(t.id)
        : c.draft?.task.id == t.id;
    final person = c.personName(t.assignee);
    Widget tile = PixelListTile(
      leading: ExcludeSemantics(
        // One box for either mark, so the titles keep their edge.
        child: _Lead(
          size: 24,
          // The box drawn without a target of its own: the row selects.
          child: c.selecting
              ? RawTapTargetScope(
                  targets: const RawTapTargets(
                    touch: Size.zero,
                    pointer: Size.zero,
                  ),
                  child: ExcludeFocus(
                    child: IgnorePointer(
                      child: PixelCheckbox(value: selected, onChanged: (_) {}),
                    ),
                  ),
                )
              : PixelAvatar(
                  initials: _initials(person),
                  tone: _tone(t.assignee),
                ),
        ),
      ),
      // Large text wraps a task's name rather than lose its end.
      title: Text(w.text(t.title), maxLines: large ? 4 : null),
      subtitle: Text(
        '${c.projectName(t.project)}${w.dot}${w.shortDate(t.due)}',
      ),
      selected: selected,
      onTap: () => c.selecting ? c.toggleSelection(t.id) : open(t),
    );
    // Checked while selecting; otherwise the open task's row is the current
    // one, and says so (the tile draws it chosen without telling).
    tile = MergeSemantics(
      child: c.selecting
          ? Semantics(checked: selected, child: tile)
          : Semantics(selected: selected, child: tile),
    );
    // Swipe actions merge their child's semantics. Keep the row's own menu
    // key beside the swipe target so screen readers can open it.
    return Row(
      children: [
        Expanded(
          child: PixelSwipeActions(
            endActions: [
              PixelSwipeAction(
                label: t.done ? w.reopen : w.complete,
                onPressed: () =>
                    act(ids, () => c.changeTasks(ids, done: !t.done)),
              ),
              PixelSwipeAction(
                label: w.delete,
                isDestructiveAction: true,
                onPressed: () => remove(ids),
              ),
            ],
            child: tile,
          ),
        ),
        // The key keeps the row's own room from the window's end.
        if (!c.selecting)
          Padding(
            padding: EdgeInsetsDirectional.only(end: grid.art(3)),
            child: rowActions(t),
          ),
      ],
    );
  }

  /// What can be done with the tasks [ids]: a row's menu and the toolbar over
  /// the picked rows offer the same.
  List<({PixelIconData glyph, String label, VoidCallback run})> acts(
    Set<String> ids,
  ) {
    final done =
        ids.isNotEmpty &&
        c.data.tasks.where((t) => ids.contains(t.id)).every((t) => t.done);
    return [
      (
        glyph: PixelIcons.success,
        label: done ? w.reopen : w.complete,
        run: () => act(ids, () => c.changeTasks(ids, done: !done)),
      ),
      (glyph: PixelIcons.folder, label: w.move, run: () => move(ids)),
      (glyph: PixelIcons.trash, label: w.delete, run: () => remove(ids)),
    ];
  }

  Widget rowActions(Task task) {
    final name = '${w.actions}${w.dot}${task.id}';
    return PixelMenu(
      semanticLabel: w.actions,
      entries: [
        for (final act in acts({task.id})) ...[
          // Delete is the loss: its row stands apart, in the danger colour.
          if (act.label == w.delete) const RawMenuEntry.divider(),
          RawMenuEntry(
            label: act.label,
            isDestructiveAction: act.label == w.delete,
            onPressed: act.run,
          ),
        ],
      ],
      builder: (_, anchor) => PixelTooltip(
        message: name,
        child: PixelIconButton(
          icon: const PixelIcon(PixelIcons.more),
          semanticLabel: name,
          flat: true,
          onPressed: anchor.toggle,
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
    showPixelToast(
      notices.forList(context),
      Text(w.deleted),
      actionLabel: Text(w.undo),
      onAction: () => c.undoDelete(removed),
    );
  });

  Future<void> move(Set<String> ids) async {
    final project = await _raise<String>(
      context: context,
      cancel: w.cancel,
      title: w.move,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final p in projects)
            PixelListTile(
              leading: _Lead(child: _ProjectCap(project: p.id)),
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
  /// (or, while selecting, picks it), and the pages step under it.
  Widget taskTable() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      PixelDataTable<Task>(
        controller: c.table,
        cellBuilder: (_, task, column) => Text(c.table.text(task, column)),
        flexOf: (column) => column.id == 'title' ? 3 : 2,
        selectable: c.selecting,
        onActivate: open,
      ),
      if (c.table.pageCount > 1) ...[
        const PixelGapY(6),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: PixelPagination(
            semanticLabel: w.pages,
            page: c.table.page,
            pageCount: c.table.pageCount,
            onPageChanged: c.table.goToPage,
          ),
        ),
      ],
    ],
  );

  /// Filters opens under its key on a wide window, beside the list it
  /// changes, and changes it as it goes; elsewhere a window, changed on
  /// Apply.
  Widget filtersKey(bool wide) {
    final f = c.filters;
    Widget key(VoidCallback onPressed) => PixelButton(
      icon: const PixelIcon(PixelIcons.filter),
      onPressed: onPressed,
      child: Text(
        f.count == 0 ? w.filters : '${w.filters} (${w.number(f.count)})',
      ),
    );
    if (!wide) return key(filterSheet);
    return PixelPopover(
      semanticLabel: w.filters,
      width: 260,
      builder: (_, anchor) => key(anchor.toggle),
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
              children: [
                filterFields(c.filters, c.filter, live: true),
                const PixelGapY(6),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: PixelButton.text(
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
  /// take several at once.
  Widget filterFields(
    TaskFilters f,
    void Function(void Function(TaskFilters) edit) change, {
    bool live = false,
  }) => Builder(
    builder: (ctx) {
      final grid = PixelGrid.of(ctx);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StintColumns(
            minWidth: 160 * em,
            spacing: grid.art(5),
            children: [
              PixelSelect<TaskStatus>(
                labelText: w.status,
                value: f.status,
                items: [
                  for (final s in TaskStatus.values)
                    PixelSelectItem(value: s, label: w.statusName(s)),
                ],
                onChanged: (v) => change((f) => f.status = v),
              ),
              PixelSelect<TaskSort>(
                labelText: w.sort,
                value: f.sort,
                items: [
                  for (final s in TaskSort.values)
                    PixelSelectItem(value: s, label: w.sortName(s)),
                ],
                onChanged: (v) => change((f) => f.sort = v),
              ),
            ],
          ),
          const PixelGapY(6),
          StintColumns(
            minWidth: 160 * em,
            spacing: grid.art(5),
            children: [
              PixelCheckboxGroup(
                legendText: w.project,
                children: [
                  for (final p in projects)
                    PixelCheckbox(
                      label: Text(w.text(p.name)),
                      value: f.projects.contains(p.id),
                      onChanged: (on) => change(
                        (f) => f.projects = on ?? false
                            ? {...f.projects, p.id}
                            : ({...f.projects}..remove(p.id)),
                      ),
                    ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  live
                      ? PixelCheckboxGroup(
                          legendText: w.assignee,
                          children: [
                            for (final p in team)
                              PixelCheckbox(
                                label: Text(w.text(p.name)),
                                value: f.assignees.contains(p.id),
                                onChanged: (on) => change(
                                  (f) => f.assignees = on ?? false
                                      ? {...f.assignees, p.id}
                                      : ({...f.assignees}..remove(p.id)),
                                ),
                              ),
                          ],
                        )
                      : PixelTagInput<String>(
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
                  const PixelGapY(5),
                  live
                      ? PixelCheckboxGroup(
                          legendText: w.labels,
                          children: [
                            for (final l in Label.values)
                              PixelCheckbox(
                                label: Text(w.labelName(l)),
                                value: f.labels.contains(l),
                                onChanged: (on) => change(
                                  (f) => f.labels = on ?? false
                                      ? {...f.labels, l}
                                      : ({...f.labels}..remove(l)),
                                ),
                              ),
                          ],
                        )
                      : PixelTagInput<Label>(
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
            ],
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
        builder: (ctx, set) =>
            filterFields(draft, (edit) => set(() => edit(draft))),
      ),
      actions: (close) => [
        PixelButton.text(
          onPressed: () {
            reset();
            close();
          },
          child: Text(w.reset),
        ),
        PixelButton.primary(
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

/// The list pane beside its detail: a rule at its end, as the side column
/// draws its own.
class _Seam extends StatelessWidget {
  const _Seam({required this.shown, required this.child});
  final bool shown;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = PixelTheme.of(context).colors;
    return PixelPaint(
      foregroundPainter: shown
          ? (canvas) => canvas.rect(
              canvas.rtl ? 0 : canvas.width - 1,
              0,
              1,
              canvas.height,
              c.edge,
            )
          : null,
      child: child,
    );
  }
}

/// One row's band of a window that runs the whole list. Each band draws the
/// window taller than itself, past its ends, and keeps only its own height of
/// it, so the bands join into one window with its corners, its light and its
/// drop only at the first and last, while the rows still build one at a time
/// as they scroll.
class _Band extends StatelessWidget {
  const _Band({
    super.key,
    required this.first,
    required this.last,
    required this.child,
  });
  final bool first, last;
  final Widget child;

  /// How far the window runs past a band it is cut from: past its corners.
  static const int _reach = 8;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final grid = PixelGrid.of(context);
    final drop = theme.effects.light ? 2 : 0;
    return ClipRect(
      child: PixelPaint(
        painter: (canvas) {
          final above = first ? 0 : _reach, below = last ? 0 : _reach;
          canvas.window(
            colors: theme.colors,
            effects: theme.effects,
            y: -above,
            h: canvas.height + above + below,
            lightDepth: first ? null : 0,
          );
        },
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            grid.art(2),
            first ? grid.art(2) : 0,
            grid.art(2),
            last ? grid.art(2 + drop) : 0,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [if (!first) const PixelDivider(indent: 5), child],
          ),
        ),
      ),
    );
  }
}

/// A short task sheet (Filters, Move, Add entry): on a phone Pixel's sheet
/// from the foot; from 600 px a dialog in the middle of the window, as Sign
/// out is. [actions] (the main one last, each given `close`) stand at its
/// end, where Pixel puts a sheet's footer and a dialog's actions; a dialog
/// adds Cancel before the main one.
Future<T?> _raise<T>({
  required BuildContext context,
  required String title,
  required String cancel,
  required WidgetBuilder builder,
  List<Widget> Function(void Function([T? result]) close)? actions,
}) {
  if (MediaQuery.sizeOf(context).width < 600) {
    final root = Navigator.of(context, rootNavigator: true);
    return showPixelBottomSheet<T>(
      context: context,
      title: Text(title),
      builder: builder,
      footer: actions?.call(([result]) => root.pop(result)) ?? const [],
    );
  }
  return showPixelDialog<T>(
    context: context,
    builder: (ctx) {
      final own =
          actions?.call(([result]) => Navigator.pop(ctx, result)) ??
          const <Widget>[];
      return PixelDialog(
        title: Text(title),
        content: builder(ctx),
        actions: [
          if (own.length > 1) ...own.take(own.length - 1),
          PixelButton.text(
            onPressed: () => Navigator.pop(ctx),
            child: Text(cancel),
          ),
          if (own.isNotEmpty) own.last,
        ],
      );
    },
  );
}
