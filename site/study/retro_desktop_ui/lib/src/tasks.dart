part of '../stint_retro_desktop.dart';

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
                  listWidth: 456,
                  listBuilder: (_) => notices.list(
                    sideBySide: sideBySide,
                    child: taskList(wide: wide, table: table),
                  ),
                  detailRouteBuilder: (builder) =>
                      RetroDesktopPageRoute<void>(builder: builder),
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
                  emptyDetailBuilder: (_) => _Pane(
                    active: false,
                    scroll: false,
                    // The window stands as tall as the list's, its placeholder in
                    // the middle of it.
                    window: RetroDesktopWindow(
                      title: Text(w.taskDetail),
                      icon: Icon(RetroDesktopGlyphs.fileText),
                      fills: true,
                      child: _centred(
                        Visibility(
                          visible: c.hasRowToOpen,
                          child: RetroDesktopEmptyState(
                            title: Text(w.chooseTask),
                            message: Text(w.chooseTaskHelp),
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
    final rows = c.visible,
        selected = c.selected,
        matches = c.filters.active && c.data.tasks.isNotEmpty;
    return _Pane(
      active: c.draft == null,
      window: RetroDesktopWindow(
        title: Text(w.tasks),
        icon: Icon(RetroDesktopGlyphs.folder),
        toolbar: c.selecting ? _selectionTools() : null,
        child: data(
          () => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 9,
            children: [
              // Its own node: a window takes a lone field's semantics into
              // its own node.
              Semantics(
                container: true,
                child: RetroDesktopSearchField(
                  hintText: w.search,
                  controller: search,
                  clearLabel: w.clear,
                  onChanged: (s) => c.filter((f) => f.search = s),
                ),
              ),
              LayoutBuilder(
                builder: (ctx, b) {
                  final filterName =
                      '${w.filters} (${w.number(c.filters.count)})';
                  final names = c.selecting
                      ? [w.stopSelecting, w.selectAll]
                      : [filterName, w.select];
                  final share = (b.maxWidth - 6) / 2;
                  final stacked = names.any(
                    (name) =>
                        TextPainter.computeWidth(
                              text: TextSpan(
                                text: name,
                                style: desk.textTheme.chrome,
                              ),
                              textDirection: Directionality.of(ctx),
                              textScaler: MediaQuery.textScalerOf(ctx),
                            ) +
                            52 >
                        share,
                  );
                  final actions = [
                    if (!c.selecting) filtersKey(filterName, popover: wide),
                    RetroDesktopButton(
                      Text(c.selecting ? w.stopSelecting : w.select),
                      wide: true,
                      onPressed: () => c.toggleSelection(),
                    ),
                    if (c.selecting)
                      RetroDesktopButton(
                        Text(w.selectAll),
                        wide: true,
                        onPressed: c.selectResults,
                      ),
                  ];
                  if (stacked) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 5,
                      children: actions,
                    );
                  }
                  // Past the look's widest button a wide one stands at its
                  // words, so the pair keeps together at the list's start.
                  if (share > 320) return Wrap(spacing: 6, children: actions);
                  return RetroDesktopEqualRow(
                    flex: List.filled(actions.length, 1),
                    gap: 6,
                    children: actions,
                  );
                },
              ),
              if (wide)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: RetroDesktopSegmentedButton<TaskLayout>(
                    label: Text(w.view),
                    showLabel: false,
                    segments: [
                      for (final l in TaskLayout.values)
                        RetroDesktopButtonSegment(l, w.layoutName(l)),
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
                      RetroDesktopChip(
                        Text(a.label),
                        onDeleted: a.clear,
                        deleteLabel: w.remove(a.label),
                      ),
                  ],
                ),
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      liveRegion: c.selecting,
                      child: Text(
                        c.selecting
                            ? w.selected(selected.length)
                            : w.totalTasks(rows.length),
                        style: desk.textTheme.sub,
                      ),
                    ),
                  ),
                  if (!c.selecting) ...[
                    _ToolButton(
                      RetroDesktopGlyphs.add,
                      label: w.newTask,
                      onPressed: create,
                    ),
                    // Two keys, apart as a toolbar's tools stand.
                    const SizedBox(width: RetroDesktopSpacing.s8),
                    _ToolButton(
                      RetroDesktopGlyphs.refresh,
                      label: w.refresh,
                      onPressed: c.refresh,
                    ),
                  ],
                ],
              ),
              if (rows.isEmpty)
                RetroDesktopEmptyState(
                  title: Text(matches ? w.noMatches : w.noTasks),
                  message: Text(matches ? w.searchHelp : w.allClear),
                  action: matches
                      ? RetroDesktopButton(
                          Text(w.reset),
                          onPressed: resetFilters,
                        )
                      : null,
                )
              else if (table)
                RetroDesktopDataTable<Task>(
                  controller: c.table,
                  cellText: c.table.text,
                  selectable: c.selecting,
                  selectAllLabel: w.selectPage,
                  onActivate: open,
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final task in rows) ...[
                      const RetroDesktopDivider(),
                      ColoredBox(
                        color:
                            selected.contains(task.id) ||
                                c.draft?.task.id == task.id
                            ? desk.colors.highlight
                            : const Color(0x00000000),
                        // The menu button keeps the tile's own inset from the
                        // list's edge.
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(
                            end: RetroDesktopSpacing.s10,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: RetroDesktopListTile(
                                  isFirst: true,
                                  title: Text(w.text(task.title)),
                                  subtitle: Text(
                                    '${c.projectName(task.project)}${w.dot}${w.shortDate(task.due).replaceAll(' ', '\u00a0')}',
                                  ),
                                  selected:
                                      selected.contains(task.id) ||
                                      c.draft?.task.id == task.id,
                                  leading: Icon(
                                    c.selecting
                                        ? (selected.contains(task.id)
                                              ? LucideIcons.squareCheck
                                              : LucideIcons.square)
                                        : (task.done
                                              ? RetroDesktopGlyphs.circleCheck
                                              : RetroDesktopGlyphs.fileText),
                                    size: 17,
                                  ),
                                  onPressed: () => c.selecting
                                      ? c.toggleSelection(task.id)
                                      : open(task),
                                ),
                              ),
                              rowMenu({
                                task.id,
                              }, '${w.actions}${w.dot}${task.id}'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// The commands on the picked rows, under the window's title; off while none
  /// is.
  Widget _selectionTools() => RetroDesktopToolbar(
    semanticLabel: w.actions,
    children: [
      for (final item in _items(c.selected))
        RetroDesktopButton(
          Text(item.label),
          onPressed: c.selected.isEmpty
              ? null
              : () => _act(item.value, Set.of(c.selected)),
        ),
    ],
  );

  bool _allDone(Set<String> ids) =>
      ids.isNotEmpty &&
      c.data.tasks.where((t) => ids.contains(t.id)).every((t) => t.done);

  // Words alone: the menu's mark column holds a check for a chosen row, so
  // Mark done's check glyph there read as done already.
  List<RetroDesktopMenuItem<_TaskAction>> _items(Set<String> ids) => [
    RetroDesktopMenuItem(
      _TaskAction.done,
      _allDone(ids) ? w.reopen : w.complete,
    ),
    RetroDesktopMenuItem(_TaskAction.move, w.move),
    RetroDesktopMenuItem(_TaskAction.delete, w.delete),
  ];

  Widget rowMenu(Set<String> ids, String label) => Builder(
    builder: (anchor) => _ToolButton(
      LucideIcons.ellipsis,
      label: label,
      onPressed: ids.isEmpty ? null : () => taskActions(anchor, Set.of(ids)),
    ),
  );

  Future<void> taskActions(BuildContext anchor, Set<String> ids) async {
    final box = anchor.findRenderObject() as RenderBox;
    final action = await showRetroDesktopMenu<_TaskAction>(
      anchor,
      anchor: box.localToGlobal(Offset.zero) & box.size,
      label: w.actions,
      items: _items(ids),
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
        showRetroDesktopSnackBar(
          notices.forList(context),
          w.deleted,
          actionLabel: w.undo,
          onAction: () => c.undoDelete(removed),
        );
      case _TaskAction.move:
        final project = await showRetroDesktopDialog<String>(
          context,
          builder: (ctx) => RetroDesktopDialog(
            title: Text(w.move),
            content: [
              for (final p in projects)
                RetroDesktopListTile(
                  isFirst: p == projects.first,
                  title: Text(w.text(p.name)),
                  leading: const Icon(RetroDesktopGlyphs.folder),
                  onPressed: () => Navigator.pop(ctx, p.id),
                ),
            ],
          ),
        );
        if (project != null && mounted) c.changeTasks(ids, project: project);
    }
  }

  /// Filters opens under its key on a wide window ([popover]), beside the
  /// list it changes, and changes it as it goes; elsewhere a sheet, changed
  /// on Apply.
  Widget filtersKey(String name, {required bool popover}) {
    Widget key(VoidCallback onPressed) =>
        RetroDesktopButton(Text(name), wide: true, onPressed: onPressed);
    if (!popover) return key(filters);
    return RetroDesktopPopover(
      semanticLabel: w.filters,
      width: 520,
      anchorBuilder: (_, toggle, _) => key(toggle),
      content: (ctx) => ConstrainedBox(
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
                  child: RetroDesktopButton(
                    Text(w.reset),
                    onPressed: resetFilters,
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
  /// edits them, a sheet's copy or the list's own. Projects, people and
  /// labels each take several at once, as groups of checks. [live]: in the
  /// popover, where status and sort stand as radios, since a select's list
  /// would close the popover it opens from.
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
                ? RetroDesktopRadioGroup<TaskStatus>(
                    labelText: w.status,
                    value: f.status,
                    options: [
                      for (final s in TaskStatus.values)
                        RetroDesktopRadio(s, w.statusName(s)),
                    ],
                    onChanged: (v) => change((f) => f.status = v),
                  )
                : RetroDesktopSelect(
                    labelText: w.status,
                    value: f.status,
                    options: [
                      for (final s in TaskStatus.values)
                        RetroDesktopOption(s, w.statusName(s)),
                    ],
                    onChanged: (v) => change((f) => f.status = v),
                  ),
          ),
          SizedBox(
            width: width,
            child: live
                ? RetroDesktopRadioGroup<TaskSort>(
                    labelText: w.sort,
                    value: f.sort,
                    options: [
                      for (final s in TaskSort.values)
                        RetroDesktopRadio(s, w.sortName(s)),
                    ],
                    onChanged: (v) => change((f) => f.sort = v),
                  )
                : RetroDesktopSelect(
                    labelText: w.sort,
                    value: f.sort,
                    options: [
                      for (final s in TaskSort.values)
                        RetroDesktopOption(s, w.sortName(s)),
                    ],
                    onChanged: (v) => change((f) => f.sort = v),
                  ),
          ),
          SizedBox(
            width: width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: gap,
              children: [
                RetroDesktopCheckboxGroup<String>(
                  labelText: w.project,
                  options: [for (final p in projects) p.id],
                  labelOf: c.projectName,
                  value: f.projects,
                  onChanged: (v) => change((f) => f.projects = v),
                ),
                RetroDesktopCheckboxGroup<Label>(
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
            child: RetroDesktopCheckboxGroup<String>(
              labelText: w.assignee,
              options: [for (final p in team) p.id],
              labelOf: c.personName,
              value: f.assignees,
              onChanged: (v) => change((f) => f.assignees = v),
            ),
          ),
        ],
      );
    },
  );

  Future<void> filters() async {
    final draft = c.filters.copy();
    await showRetroDesktopBottomSheet<void>(
      context,
      builder: (sheet) => Align(
        alignment: MediaQuery.sizeOf(sheet).width >= 600
            ? Alignment.center
            : Alignment.bottomCenter,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 390),
          child: StatefulBuilder(
            builder: (_, set) => RetroDesktopBottomSheet(
              title: Text(w.filters),
              actions: [
                RetroDesktopButton(
                  Text(w.reset),
                  onPressed: () {
                    resetFilters();
                    Navigator.pop(sheet);
                  },
                ),
                RetroDesktopButton(
                  Text(w.apply),
                  isDefaultAction: true,
                  onPressed: () {
                    c.filter((f) => f.take(draft));
                    Navigator.pop(sheet);
                  },
                ),
              ],
              child: RetroDesktopSections(
                children: [
                  filterFields(draft, (edit) => set(() => edit(draft))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Pane extends StatelessWidget {
  const _Pane({
    required this.window,
    this.active = true,
    this.footer,
    this.scroll = true,
  });
  final RetroDesktopWindow window;
  final bool active;
  final Widget? footer;

  /// False: the window fills the pane (its content scrolls itself).
  final bool scroll;
  @override
  Widget build(BuildContext context) => RawRoutePresentationScope(
    presentation: RawRoutePresentation.root,
    child: RetroDesktopScaffold(
      fullBleed: true,
      scroll: scroll,
      footer: footer,
      body: Padding(
        padding: EdgeInsets.fromLTRB(
          10,
          MediaQuery.sizeOf(context).width >= 1040 ? 24 : 12,
          10,
          scroll ? 12 : 0,
        ),
        child: scroll
            ? RetroDesktopWindowScope(
                active: active,
                compact: true,
                child: window,
              )
            // A window that fills the pane: the desk under it and its side
            // frames are kept clear, so a notice stands inside the window,
            // off its frame on every side, on the content's keyline.
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: RetroDesktopWindowScope(
                            active: active,
                            compact: true,
                            child: window,
                          ),
                        ),
                        // On a desk a notice stands centred in its pane.
                        if (!RetroDesktopTheme.of(context).desk)
                          for (final edge in const [
                            RawKeepClearEdge.start,
                            RawKeepClearEdge.end,
                          ])
                            PositionedDirectional(
                              start: edge == RawKeepClearEdge.start ? 0 : null,
                              end: edge == RawKeepClearEdge.end ? 0 : null,
                              top: 0,
                              bottom: 0,
                              width: _keptClear(context),
                              child: RawToasterKeepClear(
                                edge: edge,
                                child: const SizedBox.expand(),
                              ),
                            ),
                      ],
                    ),
                  ),
                  const RawToasterKeepClear(child: SizedBox(height: 12)),
                ],
              ),
      ),
    ),
  );
}

/// How far in from a filling window's side a notice is kept: its outline (a
/// rule and a bevel, 2), its frame (5), and as much of its body as the
/// window's content keyline stands further in than the 12 a phone's notice
/// keeps from what it clears. A notice then stands on the content's keyline.
double _keptClear(BuildContext context) {
  const notice = RetroDesktopSpacing.s12;
  final keyline = RetroDesktopTheme.of(context).density
      .apply(
        const EdgeInsets.symmetric(horizontal: RetroDesktopSpacing.s12),
        Directionality.of(context),
      )
      .left;
  const outline = RetroDesktopSpacing.s2;
  const frame = RetroDesktopSpacing.s4 + RetroDesktopSpacing.px;
  return outline + frame + keyline - notice;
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
