part of '../stint_streamline.dart';

extension _Tasks on _WorkspaceState {
  Widget tasks() => NavigatorPopHandler<void>(
    onPopWithResult: (_) => taskNavigator.currentState?.maybePop(),
    // The routes keep nodes of their own, as the app's navigator's do. Under
    // a container that merges, a route's node comes only when a list opens
    // over it, and on the web the field's input moves into it and loses the
    // focus the tap just gave it.
    // The panes split the room clear of the floating navigation.
    child: SafeArea(
      bottom: false,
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
                    listWidth: 464.0,
                    listBuilder: (_) => notices.list(
                      sideBySide: sideBySide,
                      child: _Seam(
                        shown: sideBySide,
                        child: _Column(
                          child: taskList(wide: wide, table: table),
                        ),
                      ),
                    ),
                    detailRouteBuilder: (builder) =>
                        StreamlinePageRoute<void>(builder: builder),
                    detailBuilder: (_, id) => notices.detail(
                      sideBySide: sideBySide,
                      child: _Column(
                        child: LayoutBuilder(
                          builder: (ctx, box) => box.maxWidth < 96
                              ? const SizedBox.shrink()
                              : _Editor(
                                  key: ValueKey(id),
                                  studio: this,
                                  id: id,
                                ),
                        ),
                      ),
                    ),
                    // The pane keeps its bar with no task open, so the bar runs
                    // the window's width.
                    emptyDetailBuilder: (_) => screen(
                      w.taskDetail,
                      _centred(
                        Visibility(
                          visible: c.hasRowToOpen,
                          child: StreamlineStatusView(
                            icon: const StreamlineIcon(StreamlineIcons.file),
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
      glyphKey(StreamlineIcons.refresh, w.refresh, c.refresh, flat: true),
      command,
    ];
    final controls = <Widget>[
      StreamlineSearchField(
        controller: search,
        hintText: w.titleOrId,
        semanticLabel: w.search,
        onChanged: (v) => c.filter((f) => f.search = v),
      ),
      // Side by side while both keys' words fit the row on one line.
      _KeyPair(
        first: filtersKey(wide),
        second: StreamlineButton(
          icon: StreamlineIcon(
            c.selecting ? StreamlineIcons.close : StreamlineIcons.success,
          ),
          onPressed: () => c.toggleSelection(),
          child: Text(c.selecting ? w.stopSelecting : w.select),
        ),
      ),
      if (wide)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: StreamlineSegmentedButton<TaskLayout>(
            semanticLabel: w.view,
            options: [
              for (final l in TaskLayout.values)
                StreamlineToggleOption(value: l, label: w.layoutName(l)),
            ],
            value: c.taskLayout,
            onChanged: show,
          ),
        ),
      if (f.count > 0)
        RawChipGroup(
          spacing: 8.0,
          runSpacing: 8.0,
          children: [
            if (f.status != TaskStatus.all)
              StreamlineChip(
                label: w.statusName(f.status),
                selected: true,
                onSelected: (_) => c.filter((f) => f.status = TaskStatus.all),
              ),
            for (final id in f.projects)
              StreamlineChip(
                label: c.projectName(id),
                selected: true,
                onSelected: (_) =>
                    c.filter((f) => f.projects = {...f.projects}..remove(id)),
              ),
            for (final id in f.assignees)
              StreamlineChip(
                label: c.personName(id),
                selected: true,
                onSelected: (_) =>
                    c.filter((f) => f.assignees = {...f.assignees}..remove(id)),
              ),
            for (final label in f.labels)
              StreamlineChip(
                label: w.labelName(label),
                selected: true,
                onSelected: (_) =>
                    c.filter((f) => f.labels = {...f.labels}..remove(label)),
              ),
          ],
        ),
      if (c.selecting)
        Wrap(
          spacing: 8.0,
          runSpacing: 6.0,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            StreamlineBadge(
              label: w.selected(c.selected.length),
              tone: StreamlineTone.info,
            ),
            StreamlineToolbar(
              semanticLabel: w.actions,
              children: [
                glyphKey(
                  StreamlineIcons.list,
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
    final empty = StreamlineStatusView(
      icon: StreamlineIcon(
        noMatches ? StreamlineIcons.search : StreamlineIcons.success,
      ),
      title: Text(noMatches ? w.noMatches : w.noTasks),
      message: Text(noMatches ? w.searchHelp : w.allClear),
      actions: [
        if (noMatches) StreamlineButton(onPressed: reset, child: Text(w.reset)),
      ],
    );
    Widget column(List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0) const SizedBox(height: 10),
          child,
        ],
      ],
    );
    if (c.state != DataState.ready) {
      return screen(
        w.tasks,
        actions: barKeys,
        StreamlineRefreshIndicator(
          onRefresh: c.refresh,
          child: scrolled(
            (_) => column([...controls, dataBody(() => empty)]),
            measure: _reading,
          ),
        ),
      );
    }
    // The rows build as they scroll into view, each on its own plate, the
    // plates stacked a hair apart.
    return screen(
      w.tasks,
      actions: barKeys,
      Stack(
        children: [
          StreamlineRefreshIndicator(
            onRefresh: c.refresh,
            child: LayoutBuilder(
              builder: (_, box) {
                final room = math
                    .max(
                      0.0,
                      // A table runs the pane's width.
                      math.min(
                        box.maxWidth - 2 * margin,
                        table ? box.maxWidth : _reading,
                      ),
                    )
                    .floorToDouble();
                return CustomScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        margin,
                        phone ? 8 : margin,
                        box.maxWidth - margin - room,
                        (phone ? 16 : margin) +
                            MediaQuery.paddingOf(context).bottom +
                            // Room under the last row for the New task key.
                            (c.selecting ? 0 : 72),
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
          if (!c.selecting)
            PositionedDirectional(
              end: margin,
              bottom:
                  (phone ? 16 : margin) + MediaQuery.paddingOf(context).bottom,
              child: StreamlineFloatingActionButton(
                icon: const StreamlineIcon(StreamlineIcons.plus),
                label: Text(w.newTask),
                onPressed: create,
              ),
            ),
        ],
      ),
    );
  }

  Widget _taskRow(Task t) {
    final ids = {t.id};
    final selected = c.selecting
        ? c.selected.contains(t.id)
        : c.draft?.task.id == t.id;
    final person = c.personName(t.assignee);
    Widget tile = StreamlineListTile(
      leading: ExcludeSemantics(
        // One box for either mark, so the titles keep their edge.
        child: _Lead(
          size: 24,
          child: c.selecting
              ? ExcludeFocus(
                  child: IgnorePointer(
                    child: StreamlineCheckbox(
                      value: selected,
                      onChanged: (_) {},
                    ),
                  ),
                )
              : StreamlineAvatar(initials: _initials(person)),
        ),
      ),
      // Large text wraps a task's name rather than lose its end.
      title: Text(w.text(t.title), maxLines: large ? 4 : null),
      subtitle: Text(
        '${c.projectName(t.project)}${w.dot}${w.shortDate(t.due)}',
      ),
      // The row's menu stands on its plate: the open task is one card
      // pressed in, the key on it. The key keeps its own node for a screen
      // reader; the swipe's actions go to the row's.
      // In the page's own theme: the band's plate shape is not its menu's.
      trailing: c.selecting
          ? null
          : StreamlineTheme(
              data: StreamlineTheme.of(context),
              child: rowActions(t),
            ),
      selected: selected,
      onTap: () => c.selecting ? c.toggleSelection(t.id) : open(t),
    );
    if (c.selecting) {
      tile = MergeSemantics(
        child: Semantics(checked: selected, child: tile),
      );
    }
    return StreamlineSwipeActions(
      endActions: [
        StreamlineSwipeAction(
          label: t.done ? w.reopen : w.complete,
          onPressed: () => act(ids, () => c.changeTasks(ids, done: !t.done)),
        ),
        StreamlineSwipeAction(
          label: w.delete,
          isDestructiveAction: true,
          onPressed: () => remove(ids),
        ),
      ],
      child: tile,
    );
  }

  /// What can be done with the tasks [ids]: a row's menu and the toolbar over
  /// the picked rows offer the same.
  List<({StreamlineIconData glyph, String label, VoidCallback run})> acts(
    Set<String> ids,
  ) {
    final done =
        ids.isNotEmpty &&
        c.data.tasks.where((t) => ids.contains(t.id)).every((t) => t.done);
    return [
      (
        glyph: StreamlineIcons.success,
        label: done ? w.reopen : w.complete,
        run: () => act(ids, () => c.changeTasks(ids, done: !done)),
      ),
      (glyph: StreamlineIcons.folder, label: w.move, run: () => move(ids)),
      (glyph: StreamlineIcons.trash, label: w.delete, run: () => remove(ids)),
    ];
  }

  Widget rowActions(Task task) {
    final name = '${w.actions}${w.dot}${task.id}';
    return StreamlineMenu(
      semanticLabel: w.actions,
      entries: [
        for (final act in acts({task.id})) ...[
          // Delete is the loss: its row stands apart, in the danger colour.
          if (act.label == w.delete) StreamlineMenuEntry.divider(),
          StreamlineMenuEntry(
            label: act.label,
            isDestructiveAction: act.label == w.delete,
            onPressed: act.run,
          ),
        ],
      ],
      builder: (_, anchor) => StreamlineTooltip(
        message: name,
        child: StreamlineIconButton(
          icon: const StreamlineIcon(StreamlineIcons.more),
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
    showStreamlineToast(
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
            StreamlineListTile(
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
      StreamlineDataTable<Task>(
        controller: c.table,
        cellBuilder: (_, task, column) => Text(c.table.text(task, column)),
        flexOf: (column) => column.id == 'title' ? 3 : 2,
        selectable: c.selecting,
        selectAllLabel: w.selectPage,
        onActivate: open,
      ),
      if (c.table.pageCount > 1) ...[
        const SizedBox(height: streamlineFieldSpacing),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: StreamlinePagination(
            semanticLabel: w.pages,
            page: c.table.page,
            count: c.table.pageCount,
            onChanged: c.table.goToPage,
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
    Widget key(VoidCallback onPressed) => StreamlineButton(
      icon: const StreamlineIcon(StreamlineIcons.filter),
      onPressed: onPressed,
      child: Text(
        f.count == 0 ? w.filters : '${w.filters} (${w.number(f.count)})',
      ),
    );
    if (!wide) return key(filterSheet);
    return StreamlinePopover(
      semanticLabel: w.filters,
      width: 520,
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
                const SizedBox(height: streamlineFieldSpacing),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: StreamlineButton.text(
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
  }) {
    final project = StreamlineCheckboxGroup<String>(
      legendText: w.project,
      options: [for (final p in projects) p.id],
      labelOf: c.projectName,
      value: f.projects,
      onChanged: (v) => change((f) => f.projects = v),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StintColumns(
          minWidth: 160 * em,
          spacing: streamlineFieldSpacing,
          children: [
            StreamlineSelect<TaskStatus>(
              label: w.status,
              value: f.status,
              items: [
                for (final s in TaskStatus.values)
                  StreamlineSelectItem(value: s, label: w.statusName(s)),
              ],
              onChanged: (v) => change((f) => f.status = v),
            ),
            StreamlineSelect<TaskSort>(
              label: w.sort,
              value: f.sort,
              items: [
                for (final s in TaskSort.values)
                  StreamlineSelectItem(value: s, label: w.sortName(s)),
              ],
              onChanged: (v) => change((f) => f.sort = v),
            ),
          ],
        ),
        const SizedBox(height: streamlineFieldSpacing),
        StintColumns(
          minWidth: 160 * em,
          spacing: streamlineFieldSpacing,
          children: live
              ? [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [
                      project,
                      StreamlineCheckboxGroup<Label>(
                        legendText: w.labels,
                        options: Label.values,
                        labelOf: w.labelName,
                        value: f.labels,
                        onChanged: (v) => change((f) => f.labels = v),
                      ),
                    ],
                  ),
                  StreamlineCheckboxGroup<String>(
                    legendText: w.assignee,
                    options: [for (final p in team) p.id],
                    labelOf: c.personName,
                    value: f.assignees,
                    onChanged: (v) => change((f) => f.assignees = v),
                  ),
                ]
              : [
                  project,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [
                      StreamlineMultiSelect<String>(
                        label: w.assignee,
                        hintText: w.anyone,
                        items: [
                          for (final p in team)
                            StreamlineSelectItem(
                              value: p.id,
                              label: c.personName(p.id),
                            ),
                        ],
                        values: f.assignees,
                        onChanged: (v) => change((f) => f.assignees = v),
                      ),
                      StreamlineMultiSelect<Label>(
                        label: w.labels,
                        hintText: w.anyLabel,
                        items: [
                          for (final l in Label.values)
                            StreamlineSelectItem(
                              value: l,
                              label: w.labelName(l),
                            ),
                        ],
                        values: f.labels,
                        onChanged: (v) => change((f) => f.labels = v),
                      ),
                    ],
                  ),
                ],
        ),
      ],
    );
  }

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
        StreamlineButton.text(
          onPressed: () {
            reset();
            close();
          },
          child: Text(w.reset),
        ),
        StreamlineButton.primary(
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

/// The list pane beside its detail: a line engraved at its end.
class _Seam extends StatelessWidget {
  const _Seam({required this.shown, required this.child});
  final bool shown;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!shown) return child;
    // A line engraved in the enamel, upright: its shadow, then its light.
    final night = StreamlineTheme.of(context).brightness == Brightness.dark;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: child),
        ColoredBox(
          color: night ? const Color(0x8C000000) : const Color(0x2E1C2630),
          child: const SizedBox(width: 1),
        ),
        ColoredBox(
          color: night ? const Color(0x14FFFFFF) : const Color(0xB3FFFFFF),
          child: const SizedBox(width: 1),
        ),
      ],
    );
  }
}

/// One task's plate in the list: the rows build one at a time as they
/// scroll, so each stands on a plate of its own, a hair below the last.
class _Band extends StatelessWidget {
  const _Band({
    super.key,
    required this.first,
    required this.last,
    required this.child,
  });
  final bool first, last;
  final Widget child;

  // The card's bezel: its row's plate is the card's whole face, edge to
  // edge, so a row pressed in is the card pressed in.
  static const double _bezel = 3;

  @override
  Widget build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    final shapes = theme.shapes;
    return Padding(
      padding: EdgeInsets.only(top: first ? 0 : 6),
      child: StreamlineCard(
        padding: const EdgeInsets.all(_bezel),
        child: StreamlineTheme(
          data: theme.copyWith(
            shapes: shapes.copyWith(row: shapes.card - _bezel),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// A short task sheet (Filters, Move, Add entry): on a phone Streamline's sheet
/// from the foot; from 600 px a dialog in the middle of the window, as Sign
/// out is. [actions] (the main one last, each given `close`) stand at its
/// end, where Streamline puts a sheet's footer and a dialog's actions; a dialog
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
    return showStreamlineBottomSheet<T>(
      context: context,
      title: Text(title),
      builder: builder,
      footer: actions?.call(([result]) => root.pop(result)) ?? const [],
    );
  }
  return showStreamlineDialog<T>(
    context: context,
    builder: (ctx) {
      final own =
          actions?.call(([result]) => Navigator.pop(ctx, result)) ??
          const <Widget>[];
      return StreamlineDialog(
        title: Text(title),
        content: builder(ctx),
        actions: [
          if (own.length > 1) ...own.take(own.length - 1),
          StreamlineButton.text(
            onPressed: () => Navigator.pop(ctx),
            child: Text(cancel),
          ),
          if (own.isNotEmpty) own.last,
        ],
      );
    },
  );
}

/// Two keys in one row while both fit it on one line, each at least its own
/// width: equal halves where each fits a half, else each its own width and
/// half the room to spare. Where they do not fit, one above the other at the
/// full width. Their words are never cut or broken to keep the row.
class _KeyPair extends MultiChildRenderObjectWidget {
  _KeyPair({required Widget first, required Widget second})
    : super(children: [first, second]);

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderKeyPair(Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderKeyPair pair) =>
      pair.direction = Directionality.of(context);
}

class _KeySlot extends ContainerBoxParentData<RenderBox> {}

class _RenderKeyPair extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _KeySlot>,
        RenderBoxContainerDefaultsMixin<RenderBox, _KeySlot> {
  _RenderKeyPair(this._direction);

  static const double _gap = 8, _run = 6;

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _KeySlot) child.parentData = _KeySlot();
  }

  List<RenderBox> get _keys => getChildrenAsList();

  // Each key's width in a row [width] wide, or null where they do not fit.
  List<double>? _row(double width) {
    final own = [
      for (final key in _keys) key.getMaxIntrinsicWidth(double.infinity),
    ];
    final spare = width - _gap - own[0] - own[1];
    if (spare < 0) return null;
    final half = (width - _gap) / 2;
    if (own.every((w) => w <= half)) return [half, half];
    return [for (final w in own) w + spare / 2];
  }

  Size _place(BoxConstraints constraints, {required bool dry}) {
    final keys = _keys;
    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : keys.fold(
                0.0,
                (w, k) => w + k.getMaxIntrinsicWidth(double.infinity),
              ) +
              _gap;
    Size lay(RenderBox key, double w) {
      final tight = BoxConstraints.tightFor(width: w);
      if (dry) return key.getDryLayout(tight);
      key.layout(tight, parentUsesSize: true);
      return key.size;
    }

    final row = _row(width);
    if (row != null) {
      final sizes = [for (final (i, key) in keys.indexed) lay(key, row[i])];
      final height = math.max(sizes[0].height, sizes[1].height);
      if (!dry) {
        var x = 0.0;
        for (final (i, key) in keys.indexed) {
          (key.parentData! as _KeySlot).offset = Offset(
            _direction == TextDirection.rtl ? width - x - row[i] : x,
            (height - sizes[i].height) / 2,
          );
          x += row[i] + _gap;
        }
      }
      return constraints.constrain(Size(width, height));
    }
    var y = 0.0;
    for (final (i, key) in keys.indexed) {
      final size = lay(key, width);
      if (!dry) (key.parentData! as _KeySlot).offset = Offset(0, y);
      y += size.height + (i == 0 ? _run : 0);
    }
    return constraints.constrain(Size(width, y));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _place(constraints, dry: true);

  @override
  void performLayout() => size = _place(constraints, dry: false);

  @override
  double computeMinIntrinsicWidth(double height) =>
      _keys.map((k) => k.getMinIntrinsicWidth(height)).reduce(math.max);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _keys.fold(0.0, (w, k) => w + k.getMaxIntrinsicWidth(height)) + _gap;

  double _height(double width, double Function(RenderBox, double) of) {
    final row = _row(width);
    final keys = _keys;
    if (row != null) {
      return math.max(of(keys[0], row[0]), of(keys[1], row[1]));
    }
    return of(keys[0], width) + _run + of(keys[1], width);
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _height(width, (k, w) => k.getMinIntrinsicHeight(w));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _height(width, (k, w) => k.getMaxIntrinsicHeight(w));

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
