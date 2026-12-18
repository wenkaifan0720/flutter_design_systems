part of '../stint_clay.dart';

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
                  listBuilder: (_) => notices.list(
                    sideBySide: sideBySide,
                    child: taskList(wide: wide, table: table),
                  ),
                  detailRouteBuilder: (builder) =>
                      ClayPageRoute<void>(builder: builder),
                  detailBuilder: (_, id) => notices.detail(
                    sideBySide: sideBySide,
                    child: LayoutBuilder(
                      builder: (ctx, box) => box.maxWidth < 96
                          ? const SizedBox.shrink()
                          : _Editor(key: ValueKey(id), studio: this, id: id),
                    ),
                  ),
                  // The pane keeps its bar with no task open, so the bar runs the
                  // window's width.
                  emptyDetailBuilder: (_) => ClayScreen(
                    topBar: ClayTopBar(title: Text(w.taskDetail)),
                    scroll: false,
                    body: _centred(
                      Visibility(
                        visible: c.hasRowToOpen,
                        child: ClayStateView(
                          state: ClayState.empty,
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
    final topBar = ClayTopBar(
      title: Text(w.tasks),
      actions: [
        ClayIconButton(
          tooltip: w.newTask,
          icon: const Icon(LucideIcons.listPlus),
          onPressed: create,
        ),
        ClayIconButton(
          tooltip: w.refresh,
          icon: const Icon(LucideIcons.refreshCw),
          onPressed: c.refresh,
        ),
        command,
      ],
    );
    final controls = <Widget>[
      ClaySearchField(
        controller: search,
        hintText: w.titleOrId,
        semanticLabel: w.search,
        onChanged: (v) => c.filter((f) => f.search = v),
      ),
      Builder(
        builder: (_) {
          final keys = [
            filtersKey(wide),
            ClayButton(
              icon: Icon(c.selecting ? LucideIcons.x : LucideIcons.squareCheck),
              onPressed: () => c.toggleSelection(),
              child: Text(c.selecting ? w.stopSelecting : w.select),
            ),
          ];
          // Side by side while each key's words fit its half on one line.
          return StintPair(
            first: keys.first,
            second: keys.last,
            spacing: ClaySpacing.medium,
            runSpacing: ClaySpacing.small,
          );
        },
      ),
      if (wide)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ClaySegmentedButton<TaskLayout>(
            semanticLabel: w.view,
            expanded: false,
            segments: [
              for (final l in TaskLayout.values)
                ClaySegment(value: l, label: Text(w.layoutName(l))),
            ],
            selected: c.taskLayout,
            onChanged: show,
          ),
        ),
      if (f.count > 0)
        RawChipGroup(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (f.status != TaskStatus.all)
              ClayChip(
                label: Text(w.statusName(f.status)),
                selected: true,
                onSelected: (_) => c.filter((f) => f.status = TaskStatus.all),
              ),
            for (final id in f.projects)
              ClayChip(
                label: Text(c.projectName(id)),
                selected: true,
                onSelected: (_) =>
                    c.filter((f) => f.projects = f.projects.difference({id})),
              ),
            for (final id in f.assignees)
              ClayChip(
                label: Text(c.personName(id)),
                selected: true,
                onSelected: (_) =>
                    c.filter((f) => f.assignees = f.assignees.difference({id})),
              ),
            for (final label in f.labels)
              ClayChip(
                label: Text(w.labelName(label)),
                selected: true,
                onSelected: (_) =>
                    c.filter((f) => f.labels = f.labels.difference({label})),
              ),
          ],
        ),
      if (c.selecting) _selectionBar(),
    ];
    final empty = ClayCard(
      child: ClayStateView(
        state: ClayState.empty,
        icon: Icon(noMatches ? LucideIcons.searchX : LucideIcons.partyPopper),
        title: Text(noMatches ? w.noMatches : w.noTasks),
        message: Text(noMatches ? w.searchHelp : w.allClear),
        actions: [
          if (noMatches) ClayButton(onPressed: reset, child: Text(w.reset)),
        ],
      ),
    );
    // A table pages its rows, so the page holds them all at once.
    if (c.state != DataState.ready || table) {
      return ClayPullToRefresh(
        onRefresh: c.refresh,
        child: ClayScreen(
          topBar: topBar,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: ClaySpacing.regular,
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
    // The rows build as they scroll into view, each its band of one clay
    // slab: the slab's grooves between them, its rounded ends round the first
    // and last. The page keeps the screen's own measure, margins and foot.
    final media = MediaQuery.of(context);
    final margin = ClaySpacing.pageMargin(media.size.width);
    return ClayPullToRefresh(
      onRefresh: c.refresh,
      child: ClayScreen(
        topBar: topBar,
        scroll: false,
        fullBleed: true,
        body: LayoutBuilder(
          builder: (_, box) {
            final centred = (box.maxWidth - _pageMeasure) / 2;
            final side = centred > margin ? centred : margin;
            return CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    side,
                    ClaySpacing.large,
                    side,
                    ClaySpacing.extraLarge + media.padding.bottom,
                  ),
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: ClaySpacing.regular,
                          children: [
                            ...controls,
                            // An empty list stands in the same page as a
                            // full one, so the search field the reader is
                            // typing in stays put (rebuilt elsewhere, it
                            // would lose the keys on the web).
                            if (result.isEmpty)
                              empty
                            else
                              ClaySectionHeader(
                                Text(w.totalTasks(result.length)),
                              ),
                          ],
                        ),
                      ),
                      SliverList.builder(
                        itemCount: result.length,
                        itemBuilder: (_, i) => _SlabBand(
                          key: ValueKey('task-slab-row-${result[i].id}'),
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

  /// How many rows are picked, beside the commands on them, which are off
  /// while none is.
  Widget _selectionBar() {
    final items = _items(c.selected);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: ClaySpacing.small,
      runSpacing: ClaySpacing.small,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Wrap(
          spacing: ClaySpacing.small,
          runSpacing: ClaySpacing.small,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              liveRegion: true,
              child: ClayTag(
                Text(w.selected(c.selected.length)),
                tone: ClayTagTone.accent,
              ),
            ),
            ClayIconButton(
              tooltip: w.selectAll,
              icon: const Icon(LucideIcons.listChecks),
              onPressed: c.selectResults,
            ),
          ],
        ),
        ClayButtonGroup(
          semanticLabel: w.actions,
          iconsOnly: true,
          items: [
            for (final item in items)
              ClayButtonGroupItem(
                icon: item.icon,
                label: item.label,
                onPressed: c.selected.isEmpty ? null : item.onPressed,
              ),
          ],
        ),
      ],
    );
  }

  Widget _taskRow(Task t) {
    final ids = {t.id};
    final selected = c.selecting
        ? c.selected.contains(t.id)
        : c.draft?.task.id == t.id;
    final tile = ClayListTile(
      leading: c.selecting
          ? ExcludeSemantics(
              child: ClayCheckMark(value: selected, states: const {}),
            )
          : ExcludeSemantics(
              child: ClayAvatar(
                name: c.personName(t.assignee),
                size: 36,
                tint:
                    _tints[team.indexWhere((p) => p.id == t.assignee) %
                        _tints.length],
              ),
            ),
      title: Text(w.text(t.title)),
      subtitle: Text(
        '${c.projectName(t.project)}${w.dot}${w.shortDate(t.due)}',
      ),
      // The tile's own chosen plate, its words in the chosen row's colours.
      selected: selected,
      checked: c.selecting ? selected : null,
      showChevron: false,
      onTap: () => c.selecting ? c.toggleSelection(t.id) : open(t),
    );
    // Swipe actions merge their child's semantics. Keep the row's own menu
    // ball beside the swipe target so screen readers can open it.
    return Row(
      children: [
        Expanded(
          child: ClaySwipeRow(
            endActions: [
              ClaySwipeAction(
                label: Text(t.done ? w.reopen : w.complete),
                icon: Icon(LucideIcons.check),
                onPressed: () =>
                    act(ids, () => c.changeTasks(ids, done: !t.done)),
              ),
              ClaySwipeAction(
                label: Text(w.delete),
                icon: Icon(LucideIcons.trash2),
                isDestructiveAction: true,
                onPressed: () => remove(ids),
              ),
            ],
            child: Semantics(selected: selected, child: tile),
          ),
        ),
        if (!c.selecting)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: ClaySpacing.small),
            child: actions(ids, t.id),
          ),
      ],
    );
  }

  List<ClayMenuItem> _items(Set<String> ids) {
    final done =
        ids.isNotEmpty &&
        c.data.tasks.where((t) => ids.contains(t.id)).every((t) => t.done);
    return [
      ClayMenuItem(
        label: Text(done ? w.reopen : w.complete),
        icon: Icon(done ? LucideIcons.rotateCcw : LucideIcons.check),
        onPressed: () => act(ids, () => c.changeTasks(ids, done: !done)),
      ),
      ClayMenuItem(
        label: Text(w.move),
        icon: Icon(LucideIcons.folderInput),
        onPressed: () => move(ids),
      ),
      ClayMenuItem(
        label: Text(w.delete),
        icon: Icon(LucideIcons.trash2),
        isDestructiveAction: true,
        onPressed: () => remove(ids),
      ),
    ];
  }

  Widget actions(Set<String> ids, String label) {
    return ClayMenu(
      alignEnd: true,
      semanticLabel: w.actions,
      items: _items(ids),
      builder: (_, toggle, _) => ClayIconButton.plain(
        tooltip: '${w.actions}${w.dot}$label',
        icon: const Icon(LucideIcons.ellipsis),
        onPressed: toggle,
      ),
    );
  }

  Future<void> act(Set<String> ids, VoidCallback change) async {
    if (ids.contains(c.draft?.task.id) && !await mayLeave()) return;
    if (mounted) change();
  }

  void remove(Set<String> ids) => act(ids, () {
    final removed = c.deleteTasks(ids);
    showClayToast(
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
      builder: (ctx) => ClayGroup(
        children: [
          for (final (i, p) in projects.indexed)
            ClayListTile(
              leading: ClayIconTile(
                tint: _tints[i % _tints.length],
                child: const Icon(LucideIcons.folder),
              ),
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
    spacing: ClaySpacing.regular,
    children: [
      ClaySectionHeader(Text(w.totalTasks(count))),
      ClayDataTable<Task>(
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
    Widget key(VoidCallback onPressed) => ClayButton(
      icon: const Icon(LucideIcons.listFilter),
      onPressed: onPressed,
      child: Text(
        f.count == 0 ? w.filters : '${w.filters} (${w.number(f.count)})',
      ),
    );
    if (!wide) return key(filterSheet);
    return ClayPopover(
      semanticLabel: w.filters,
      width: 520,
      builder: (_, toggle, _) => key(toggle),
      content: (ctx, close) => ConstrainedBox(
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
              spacing: ClaySpacing.regular,
              children: [
                filterFields(c.filters, c.filter, live: true),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: ClayButton.text(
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
      const gap = ClaySpacing.large;
      final width = paired ? (box.maxWidth - gap) / 2 : box.maxWidth;
      return Wrap(
        spacing: gap,
        runSpacing: ClaySpacing.regular,
        children: [
          SizedBox(
            width: width,
            child: ClaySelect(
              labelText: w.status,
              value: f.status,
              items: [
                for (final s in TaskStatus.values)
                  ClaySelectItem(value: s, label: Text(w.statusName(s))),
              ],
              onChanged: (v) => change((f) => f.status = v),
            ),
          ),
          SizedBox(
            width: width,
            child: ClaySelect(
              labelText: w.sort,
              value: f.sort,
              items: [
                for (final s in TaskSort.values)
                  ClaySelectItem(value: s, label: Text(w.sortName(s))),
              ],
              onChanged: (v) => change((f) => f.sort = v),
            ),
          ),
          SizedBox(
            width: width,
            child: ClayCheckboxGroup<String>(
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
              spacing: ClaySpacing.regular,
              children: [
                live
                    ? ClayCheckboxGroup<String>(
                        labelText: w.assignee,
                        options: [for (final p in team) p.id],
                        labelOf: c.personName,
                        value: f.assignees,
                        onChanged: (v) => change((f) => f.assignees = v),
                      )
                    : ClayTagInput<String>(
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
                    ? ClayCheckboxGroup<Label>(
                        labelText: w.labels,
                        options: Label.values,
                        labelOf: w.labelName,
                        value: f.labels,
                        onChanged: (v) => change((f) => f.labels = v),
                      )
                    : ClayTagInput<Label>(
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
        (
          label: w.reset,
          run: () {
            reset();
            close();
          },
        ),
        (
          label: w.apply,
          run: () {
            c.filter((f) => f.take(draft));
            close();
          },
        ),
      ],
    );
  }
}

/// The Tasks table on Clay's own controller.
class _TaskTable extends ClayTableController<Task> with TaskRows {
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
class _TaskColumn extends ClayDataColumn<Task> {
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

/// The screen's page measure between its margins.
const double _pageMeasure = 1080;

/// One row's band of a clay slab that runs the whole list. Each band paints
/// the slab taller than itself and keeps only its own height of it, so the
/// bands join into one slab with its rounded ends and shadow only at the
/// first and last, while the rows still build one at a time as they scroll.
class _SlabBand extends StatelessWidget {
  const _SlabBand({
    super.key,
    required this.first,
    required this.last,
    required this.child,
  });
  final bool first, last;
  final Widget child;

  /// How far the slab runs past a band it is cut from: past its corners and
  /// the soft edge of its shadow.
  static const double _reach = 72;

  @override
  Widget build(BuildContext context) {
    final colors = context.clayTheme.colors;
    return ClipRect(
      clipper: _BandClip(first: first, last: last, reach: _reach),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: first ? 0 : -_reach,
            bottom: last ? 0 : -_reach,
            child: ClaySurface(
              decoration: ClaySurfaceDecoration.raised(
                colors,
                radius: context.clayTheme.shapeScheme.corners.large,
              ),
            ),
          ),
          IconTheme.merge(
            data: IconThemeData(color: colors.textSecondary),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!first)
                  const ClayGroove(
                    indent: ClayListTile.leadingExtent,
                    endIndent: ClaySpacing.roomy,
                  ),
                child,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Cuts a band out of the slab across its height only: the shadow at its
/// sides stays, and at the first and last band the slab's ends and the
/// shadow under them.
class _BandClip extends CustomClipper<Rect> {
  const _BandClip({
    required this.first,
    required this.last,
    required this.reach,
  });
  final bool first, last;
  final double reach;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(
    -reach,
    first ? -reach : 0,
    size.width + reach,
    last ? size.height + reach : size.height,
  );

  @override
  bool shouldReclip(_BandClip old) =>
      old.first != first || old.last != last || old.reach != reach;
}

/// A short task sheet (Filters, Move, Add entry): on a phone Clay's sheet
/// from the foot; from 600 px a dialog in the middle of the window, as Start
/// a timer and Sign out are, rather than a panel set down on its foot. [actions] (the main
/// one last, each given `close`) stand at its end; a dialog adds Cancel before
/// the main one.
Future<T?> _raise<T>({
  required BuildContext context,
  required String title,
  required String cancel,
  required WidgetBuilder builder,
  List<_FormKey> Function(void Function([T? result]) close)? actions,
}) {
  if (MediaQuery.sizeOf(context).width < 600) {
    return showClayBottomSheet<T>(
      context: context,
      title: title,
      builder: (ctx) {
        final own =
            actions?.call(([result]) => Navigator.pop(ctx, result)) ??
            const <_FormKey>[];
        return SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: ClaySpacing.large,
            children: [
              builder(ctx),
              if (own.isNotEmpty)
                ClayButton.filled(
                  onPressed: own.last.run,
                  child: Text(own.last.label),
                ),
              for (final key in own.reversed.skip(1))
                ClayButton.text(onPressed: key.run, child: Text(key.label)),
            ],
          ),
        );
      },
    );
  }
  return showClayDialog<T>(
    context: context,
    builder: (ctx) {
      final own =
          actions?.call(([result]) => Navigator.pop(ctx, result)) ??
          const <_FormKey>[];
      return ClayDialog(
        title: Text(title),
        content: SingleChildScrollView(child: builder(ctx)),
        actions: [
          for (final key in own.reversed.skip(1))
            ClayDialogAction(label: Text(key.label), onPressed: key.run),
          ClayDialogAction(
            label: Text(cancel),
            onPressed: () => Navigator.pop(ctx),
          ),
          if (own.isNotEmpty)
            ClayDialogAction(
              label: Text(own.last.label),
              isDefaultAction: true,
              onPressed: own.last.run,
            ),
        ],
      );
    },
  );
}

/// A button of a short form: its label and what it does.
typedef _FormKey = ({String label, VoidCallback run});
