part of '../stint_keycap.dart';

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
                      KeycapPageRoute<void>(builder: builder),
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
                  emptyDetailBuilder: (_) => KeycapScreen(
                    topBar: KeycapAppBar(title: Text(w.taskDetail)),
                    scroll: false,
                    body: _centred(
                      Visibility(
                        visible: c.hasRowToOpen,
                        child: KeycapEmptyState(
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
    final topBar = KeycapAppBar(
      title: Text(w.tasks),
      actions: [
        glyphKey(LucideIcons.listPlus, w.newTask, create),
        glyphKey(LucideIcons.refreshCw, w.refresh, c.refresh),
        command,
      ],
    );
    final controls = <Widget>[
      KeycapSearchField(
        controller: search,
        hintText: w.titleOrId,
        semanticLabel: w.search,
        onChanged: (v) => c.filter((f) => f.search = v),
      ),
      Builder(
        builder: (_) {
          final keys = [
            filtersKey(wide),
            KeycapButton(
              icon: Icon(c.selecting ? LucideIcons.x : LucideIcons.squareCheck),
              onPressed: () => c.toggleSelection(),
              child: Text(c.selecting ? w.stopSelecting : w.select),
            ),
          ];
          // Side by side while each key's words fit its half on one line.
          return StintPair(
            first: keys.first,
            second: keys.last,
            spacing: KeycapMetrics.keyGap,
            runSpacing: KeycapSpacing.small,
          );
        },
      ),
      if (wide)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: KeycapSegmentedButton<TaskLayout>(
            semanticLabel: w.view,
            expand: false,
            segments: [
              for (final l in TaskLayout.values)
                KeycapSegment(value: l, label: Text(w.layoutName(l))),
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
              KeycapChip(
                Text(w.statusName(f.status)),
                selected: true,
                onSelected: (_) => c.filter((f) => f.status = TaskStatus.all),
              ),
            for (final id in f.projects)
              KeycapChip(
                Text(c.projectName(id)),
                selected: true,
                onSelected: (_) =>
                    c.filter((f) => f.projects = f.projects.difference({id})),
              ),
            for (final id in f.assignees)
              KeycapChip(
                Text(c.personName(id)),
                selected: true,
                onSelected: (_) =>
                    c.filter((f) => f.assignees = f.assignees.difference({id})),
              ),
            for (final label in f.labels)
              KeycapChip(
                Text(w.labelName(label)),
                selected: true,
                onSelected: (_) =>
                    c.filter((f) => f.labels = f.labels.difference({label})),
              ),
          ],
        ),
      if (c.selecting) _selectionBar(),
    ];
    final empty = KeycapStatusView(
      status: KeycapStatus.empty,
      icon: Icon(noMatches ? LucideIcons.searchX : LucideIcons.partyPopper),
      title: Text(noMatches ? w.noMatches : w.noTasks),
      message: Text(noMatches ? w.searchHelp : w.allClear),
      action: noMatches
          ? KeycapButton(onPressed: reset, child: Text(w.reset))
          : null,
    );
    if (c.state != DataState.ready) {
      return KeycapRefresh(
        onRefresh: c.refresh,
        child: KeycapScreen(
          topBar: topBar,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KeycapSpacing.regular,
            children: [...controls, dataBody(() => empty)],
          ),
        ),
      );
    }
    // The rows build as they scroll into view, each its band of one page
    // well cut into the case: the well's rules between them, its rounded
    // ends round the first and last. The page keeps the screen's margins.
    final media = MediaQuery.of(context);
    final margin = KeycapSpacing.pageMargin(media.size.width);
    return KeycapRefresh(
      onRefresh: c.refresh,
      child: KeycapScreen(
        topBar: topBar,
        scroll: false,
        fullBleed: true,
        body: LayoutBuilder(
          builder: (_, box) {
            final wide = box.maxWidth - 2 * margin > KeycapScreen.pageWidth;
            return CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverPadding(
                  // On the bar title's start edge, as the screen sets its
                  // own pages.
                  padding: EdgeInsetsDirectional.fromSTEB(
                    margin,
                    KeycapSpacing.small,
                    wide
                        ? box.maxWidth - margin - KeycapScreen.pageWidth
                        : margin,
                    KeycapSpacing.huge + media.padding.bottom,
                  ),
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: KeycapSpacing.regular,
                          children: [
                            ...controls,
                            // An empty list stands in the same page as a
                            // full one, so the search field the reader is
                            // typing in stays put (rebuilt elsewhere, it
                            // would lose the keys on the web).
                            if (result.isEmpty)
                              empty
                            else
                              KeycapSectionHeader(
                                Text(w.totalTasks(result.length)),
                              ),
                          ],
                        ),
                      ),
                      if (table && result.isNotEmpty)
                        SliverToBoxAdapter(child: taskTable())
                      else
                        SliverList.builder(
                          itemCount: result.length,
                          itemBuilder: (_, i) => _WellBand(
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

  /// How many rows are picked, over the commands on them, which are off while
  /// none is. Those the pane has no room for go under More.
  Widget _selectionBar() {
    final items = _items(c.selected);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KeycapSpacing.small,
      children: [
        Wrap(
          spacing: KeycapSpacing.small,
          runSpacing: KeycapSpacing.small,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              liveRegion: true,
              child: KeycapTag(
                Text(w.selected(c.selected.length)),
                tone: KeycapTone.info,
              ),
            ),
            KeycapButton.text(
              onPressed: c.selectResults,
              child: Text(w.selectAll),
            ),
          ],
        ),
        KeycapToolbar(
          semanticLabel: w.actions,
          expand: false,
          overflowBuilder: (_, hidden) => KeycapMenu(
            semanticLabel: w.more,
            entries: [for (final i in hidden) items[i]],
            builder: (_, anchor) => KeycapIconButton(
              icon: const Icon(LucideIcons.ellipsis),
              semanticLabel: w.more,
              onPressed: anchor.toggle,
            ),
          ),
          children: [
            for (final item in items)
              KeycapButton(
                isDestructiveAction: item.isDestructiveAction,
                onPressed: c.selected.isEmpty ? null : item.onPressed,
                child: Text(item.label),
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
    Widget tile = KeycapListTile(
      leading: ExcludeSemantics(
        child: c.selecting
            ? _Lead(
                child: KeycapToggleKey(
                  theme: theme,
                  states: const {},
                  latched: selected,
                  shape: KeycapToggleShape.square,
                  legend: (color, t) => CustomPaint(
                    size: const Size.square(14),
                    painter: _Tick(t, color),
                  ),
                ),
              )
            : KeycapAvatar(name: c.personName(t.assignee), size: 36),
      ),
      title: Text(w.text(t.title)),
      // A task's name and date wrap rather than lose their ends.
      maxTitleLines: 4,
      maxSubtitleLines: 3,
      subtitle: Text(
        '${c.projectName(t.project)}${w.dot}${w.shortDate(t.due)}',
      ),
      selected: selected,
      showChevron: false,
      onTap: () => c.selecting ? c.toggleSelection(t.id) : open(t),
    );
    if (c.selecting) {
      tile = MergeSemantics(
        child: Semantics(checked: selected, child: tile),
      );
    }
    // Swipe actions merge their child's semantics. Keep the row's own menu
    // key beside the swipe target so screen readers can open it. The chosen
    // row's lit floor runs on under the key, one row to the well's end, as
    // the tile's own floor is lit.
    final lit = theme.colors.pageSelected;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
      color: selected ? lit : lit.withValues(alpha: 0),
      child: Row(
        children: [
          Expanded(
            child: KeycapSwipeActions(
              endActions: [
                RawSwipeAction(
                  label: t.done ? w.reopen : w.complete,
                  onPressed: () =>
                      act(ids, () => c.changeTasks(ids, done: !t.done)),
                ),
                RawSwipeAction(
                  label: w.delete,
                  isDestructiveAction: true,
                  onPressed: () => remove(ids),
                ),
              ],
              child: tile,
            ),
          ),
          // The key keeps the row's own inset from the well's end, as the
          // avatar does from its start.
          if (!c.selecting)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: KeycapSpacing.regular,
              ),
              child: actions(ids, t.id),
            ),
        ],
      ),
    );
  }

  List<RawMenuEntry> _items(Set<String> ids) {
    final done =
        ids.isNotEmpty &&
        c.data.tasks.where((t) => ids.contains(t.id)).every((t) => t.done);
    return [
      RawMenuEntry(
        label: done ? w.reopen : w.complete,
        onPressed: () => act(ids, () => c.changeTasks(ids, done: !done)),
      ),
      RawMenuEntry(label: w.move, onPressed: () => move(ids)),
      RawMenuEntry(
        label: w.delete,
        isDestructiveAction: true,
        onPressed: () => remove(ids),
      ),
    ];
  }

  Widget actions(Set<String> ids, String label) {
    final items = _items(ids);
    final name = '${w.actions}${w.dot}$label';
    return KeycapMenu(
      semanticLabel: w.actions,
      entries: [
        ...items.take(2),
        const RawMenuEntry.divider(),
        // Delete is the loss: its row is printed in the danger ink.
        items.last,
      ],
      builder: (_, anchor) => KeycapTooltip(
        message: name,
        child: KeycapIconButton(
          icon: const Icon(LucideIcons.ellipsis),
          semanticLabel: name,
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
    showKeycapToast(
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
      builder: (ctx) => KeycapListGroup(
        children: [
          for (final p in projects)
            KeycapListTile(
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
  /// (or, while selecting, picks it), and done tasks come a page at a time
  /// under it.
  Widget taskTable() => ListenableBuilder(
    listenable: c.table,
    builder: (_, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KeycapSpacing.regular,
      children: [
        KeycapDataTable<Task>(
          controller: c.table,
          selectable: c.selecting,
          onActivate: open,
          cellText: c.table.text,
        ),
        if (c.table.pageCount > 1)
          Center(
            child: KeycapPagination(
              semanticLabel: w.pages,
              page: c.table.page + 1,
              pageCount: c.table.pageCount,
              onPageChanged: (p) => c.table.goToPage(p - 1),
            ),
          ),
      ],
    ),
  );

  /// Filters opens under its key on a wide window, beside the list it
  /// changes, and changes it as it goes; elsewhere a sheet, changed on Apply.
  Widget filtersKey(bool wide) {
    final f = c.filters;
    Widget key(VoidCallback onPressed) => KeycapButton(
      icon: const Icon(LucideIcons.listFilter),
      onPressed: onPressed,
      child: Text(
        f.count == 0 ? w.filters : '${w.filters} (${w.number(f.count)})',
      ),
    );
    if (!wide) return key(filterSheet);
    return KeycapPopover(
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
              spacing: KeycapSpacing.regular,
              children: [
                filterFields(c.filters, c.filter, live: true),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: KeycapButton.text(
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

  /// The fields of the filters [f], two to a row where they fit; [change]
  /// edits them, a sheet's copy or the list's own. People and labels each
  /// take several at once.
  Widget filterFields(
    TaskFilters f,
    void Function(void Function(TaskFilters) edit) change, {
    bool live = false,
  }) => LayoutBuilder(
    builder: (ctx, box) {
      final paired =
          MediaQuery.sizeOf(ctx).width >= 600 &&
          box.maxWidth / MediaQuery.textScalerOf(ctx).scale(1) >= 350;
      const gap = KeycapSpacing.large;
      final width = paired ? (box.maxWidth - gap) / 2 : box.maxWidth;
      return Wrap(
        spacing: gap,
        runSpacing: KeycapSpacing.regular,
        children: [
          SizedBox(
            width: width,
            child: KeycapSelect(
              labelText: w.status,
              value: f.status,
              items: [
                for (final s in TaskStatus.values)
                  KeycapSelectItem(value: s, label: Text(w.statusName(s))),
              ],
              onChanged: (v) => change((f) => f.status = v),
            ),
          ),
          SizedBox(
            width: width,
            child: KeycapSelect(
              labelText: w.sort,
              value: f.sort,
              items: [
                for (final s in TaskSort.values)
                  KeycapSelectItem(value: s, label: Text(w.sortName(s))),
              ],
              onChanged: (v) => change((f) => f.sort = v),
            ),
          ),
          SizedBox(
            width: width,
            child: KeycapCheckboxGroup<String>(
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
              spacing: KeycapSpacing.regular,
              children: [
                live
                    ? KeycapCheckboxGroup<String>(
                        labelText: w.assignee,
                        options: [for (final p in team) p.id],
                        labelOf: c.personName,
                        value: f.assignees,
                        onChanged: (v) => change((f) => f.assignees = v),
                      )
                    : KeycapTagInput<String>(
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
                    ? KeycapCheckboxGroup<Label>(
                        labelText: w.labels,
                        options: Label.values,
                        labelOf: w.labelName,
                        value: f.labels,
                        onChanged: (v) => change((f) => f.labels = v),
                      )
                    : KeycapTagInput<Label>(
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
        builder: (ctx, set) =>
            filterFields(draft, (edit) => set(() => edit(draft))),
      ),
      actions: (close) => [
        KeycapButton.text(
          onPressed: () {
            reset();
            close();
          },
          child: Text(w.reset),
        ),
        KeycapButton.accent(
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

/// One row's band of a page well that runs the whole list. Each band draws
/// the well taller than itself and keeps only its own height of it, so the
/// bands join into one well with its rounded ends only at the first and
/// last, while the rows still build one at a time as they scroll.
class _WellBand extends StatelessWidget {
  const _WellBand({
    super.key,
    required this.first,
    required this.last,
    required this.child,
  });
  final bool first, last;
  final Widget child;

  /// How far the well runs past a band it is cut from: past its corners.
  static const double _reach = 48;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: first ? 0 : -_reach,
          bottom: last ? 0 : -_reach,
          child: const KeycapWell(page: true),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!first)
              const KeycapDivider(
                indent: KeycapSpacing.regular,
                endIndent: KeycapSpacing.regular,
              ),
            child,
          ],
        ),
      ],
    ),
  );
}

/// A short task sheet (Filters, Move, Add entry): on a phone Keycap's sheet
/// from the keyboard's front edge; from 600 px a dialog in the middle of the
/// window, as Start a timer and Sign out are. [actions] (the main
/// one last, each given `close`) stand at its end; a dialog adds Cancel before
/// the main one.
Future<T?> _raise<T>({
  required BuildContext context,
  required String title,
  required String cancel,
  required WidgetBuilder builder,
  List<Widget> Function(void Function([T? result]) close)? actions,
}) {
  if (MediaQuery.sizeOf(context).width < 600) {
    final root = Navigator.of(context, rootNavigator: true);
    return showKeycapBottomSheet<T>(
      context: context,
      title: Text(title),
      builder: (ctx) => SingleChildScrollView(child: builder(ctx)),
      footer: actions?.call(([result]) => root.pop(result)) ?? const [],
    );
  }
  return showKeycapDialog<T>(
    context: context,
    builder: (ctx) {
      final own =
          actions?.call(([result]) => Navigator.pop(ctx, result)) ??
          const <Widget>[];
      return KeycapDialog(
        title: Text(title),
        content: SingleChildScrollView(child: builder(ctx)),
        actions: [
          if (own.length > 1) ...own.take(own.length - 1),
          KeycapButton.text(
            onPressed: () => Navigator.pop(ctx),
            child: Text(cancel),
          ),
          if (own.isNotEmpty) own.last,
        ],
      );
    },
  );
}
