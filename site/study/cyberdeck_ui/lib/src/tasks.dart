part of '../stint_cyberdeck.dart';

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
                final sideBySide = PaneNotices.sideBySideAt(panes.maxWidth);
                return RawListDetail<String>(
                  selectedItem: c.draft?.task.id,
                  onSelectedItemChanged: (id) {
                    if (id == null) c.openTask(null);
                  },
                  listWidth: 462,
                  listBuilder: (_) =>
                      notices.list(sideBySide: sideBySide, child: taskList()),
                  detailRouteBuilder: (builder) =>
                      CyberdeckPageRoute<void>(builder: builder),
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
                  emptyDetailBuilder: (_) => CyberdeckScreen(
                    topBar: CyberdeckAppBar(title: Text(w.taskDetail)),
                    scroll: false,
                    body: _centred(
                      Visibility(
                        visible: c.hasRowToOpen,
                        child: CyberdeckEmptyState(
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

  Widget taskList() {
    final f = c.filters, result = c.visible;
    final noMatches = c.data.tasks.isNotEmpty && f.active;
    final topBar = CyberdeckAppBar(
      title: Text(w.tasks),
      actions: [glyphKey(LucideIcons.refreshCw, w.refresh, c.refresh), command],
    );
    Widget chip(String label, VoidCallback clear) => CyberdeckChip(
      label: Text(label),
      selected: true,
      onSelected: (_) => clear(),
    );
    final controls = <Widget>[
      Semantics(
        label: w.search,
        child: CyberdeckSearchField(
          controller: search,
          hintText: w.titleOrId,
          onChanged: (v) => c.filter((f) => f.search = v),
        ),
      ),
      // Side by side while each key's words fit its half on one line.
      StintPair(
        first: CyberdeckButton(
          icon: const Icon(LucideIcons.listFilter),
          onPressed: filterSheet,
          child: Text(
            f.count == 0 ? w.filters : '${w.filters} (${w.number(f.count)})',
          ),
        ),
        second: CyberdeckButton(
          icon: Icon(c.selecting ? LucideIcons.x : LucideIcons.squareCheck),
          onPressed: () => c.toggleSelection(),
          child: Text(c.selecting ? w.stopSelecting : w.select),
        ),
        spacing: CyberdeckSpacing.small,
        runSpacing: CyberdeckSpacing.small,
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
          ],
        ),
      if (c.selecting) _selectionBar(),
    ];
    final empty = noMatches
        ? CyberdeckEmptyState(
            icon: Icon(LucideIcons.searchX),
            title: Text(w.noMatches),
            message: Text(w.searchHelp),
            action: CyberdeckButton(onPressed: reset, child: Text(w.reset)),
          )
        : CyberdeckEmptyState(
            icon: Icon(LucideIcons.partyPopper),
            title: Text(w.noTasks),
            message: Text(w.allClear),
          );
    if (c.state != DataState.ready) {
      return CyberdeckRefreshIndicator(
        onRefresh: c.refresh,
        child: CyberdeckScreen(
          topBar: topBar,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CyberdeckSpacing.regular,
            children: [...controls, dataBody(() => empty)],
          ),
        ),
      );
    }
    // The rows build as they scroll into view, each its band of one data
    // frame: the frame's rules between them, its cut corners round the
    // first and last.
    return CyberdeckRefreshIndicator(
      onRefresh: c.refresh,
      child: CyberdeckScreen(
        topBar: topBar,
        scroll: false,
        body: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CyberdeckSpacing.regular,
                children: [
                  ...controls,
                  // An empty list stands in the same page as a full one, so
                  // the search field the reader is typing in stays put
                  // (rebuilt elsewhere, it would lose the keys on the web).
                  if (result.isEmpty)
                    empty
                  else
                    CyberdeckSectionHeader(
                      title: Text(w.totalTasks(result.length)),
                    ),
                ],
              ),
            ),
            SliverList.builder(
              itemCount: result.length,
              itemBuilder: (_, i) => _FrameBand(
                key: ValueKey('task-frame-row-${result[i].id}'),
                first: i == 0,
                last: i == result.length - 1,
                child: _taskRow(result[i], i < result.length - 1),
              ),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: CyberdeckSpacing.large),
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
      spacing: CyberdeckSpacing.small,
      children: [
        Wrap(
          spacing: CyberdeckSpacing.small,
          runSpacing: CyberdeckSpacing.small,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              liveRegion: true,
              child: CyberdeckTag(
                label: Text(w.selected(c.selected.length)),
                tone: CyberdeckTagTone.info,
              ),
            ),
            CyberdeckButton.text(
              onPressed: c.selectResults,
              child: Text(w.selectAll),
            ),
          ],
        ),
        CyberdeckButtonGroup(
          semanticLabel: w.actions,
          children: [
            for (final item in items)
              CyberdeckButton(
                icon: item.icon,
                isDestructiveAction: item.isDestructiveAction,
                onPressed: c.selected.isEmpty ? null : item.onPressed,
                child: item.label,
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
    Widget tile = CyberdeckListTile(
      leading: ExcludeSemantics(
        child: c.selecting
            ? _Lead(
                child: CyberdeckCheckIndicator(
                  value: selected,
                  states: const <WidgetState>{},
                ),
              )
            : _Avatar(id: t.assignee, name: c.personName(t.assignee)),
      ),
      // A task's name may take a second line rather than lose its end.
      title: Text(w.text(t.title), maxLines: 2),
      subtitle: Text(
        '${c.projectName(t.project)}${w.dot}${w.shortDate(t.due)}',
      ),
      selected: selected,
      // Out of selection the rule runs under the actions key too.
      showRule: rule && c.selecting,
      onTap: () => c.selecting ? c.toggleSelection(t.id) : open(t),
    );
    if (c.selecting) {
      tile = MergeSemantics(
        child: Semantics(checked: selected, child: tile),
      );
    }
    final swipe = CyberdeckSwipeActions(
      endActions: [
        RawSwipeAction(
          label: t.done ? w.reopen : w.complete,
          onPressed: () => act(ids, () => c.changeTasks(ids, done: !t.done)),
        ),
        RawSwipeAction(
          label: w.delete,
          isDestructiveAction: true,
          onPressed: () => remove(ids),
        ),
      ],
      child: tile,
    );
    if (c.selecting) return swipe;
    // A row with onTap is one button and takes in what it holds, so the
    // actions key stands beside it, its own node, inset from the frame's end
    // as the avatar is from its start.
    final row = Row(
      children: [
        Expanded(child: swipe),
        Padding(
          padding: const EdgeInsetsDirectional.only(
            end: CyberdeckSpacing.regular,
          ),
          child: actions(ids, t.id),
        ),
      ],
    );
    if (!rule) return row;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: CyberdeckTheme.of(context).colors.rule),
        ),
      ),
      child: row,
    );
  }

  List<CyberdeckMenuItem> _items(Set<String> ids) {
    final done =
        ids.isNotEmpty &&
        c.data.tasks.where((t) => ids.contains(t.id)).every((t) => t.done);
    return [
      CyberdeckMenuItem(
        label: Text(done ? w.reopen : w.complete),
        icon: Icon(done ? LucideIcons.rotateCcw : LucideIcons.check),
        onPressed: () => act(ids, () => c.changeTasks(ids, done: !done)),
      ),
      CyberdeckMenuItem(
        label: Text(w.move),
        icon: Icon(LucideIcons.folderInput),
        onPressed: () => move(ids),
      ),
      // Delete is the loss: its row is printed in the danger ink.
      CyberdeckMenuItem(
        label: Text(w.delete),
        icon: Icon(LucideIcons.trash2),
        isDestructiveAction: true,
        onPressed: () => remove(ids),
      ),
    ];
  }

  Widget actions(Set<String> ids, String label) {
    final name = '${w.actions}${w.dot}$label';
    return CyberdeckMenu(
      semanticLabel: w.actions,
      items: _items(ids),
      anchorBuilder: (_, anchor) => CyberdeckTooltip(
        message: name,
        child: CyberdeckIconButton(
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
    showCyberdeckToast(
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
      builder: (ctx) => CyberdeckDataFrame(
        children: [
          for (final (i, p) in projects.indexed)
            CyberdeckListTile(
              leading: _Lead(child: _ProjectMark(project: p.id)),
              title: Text(w.text(p.name)),
              showRule: i < projects.length - 1,
              onTap: () => Navigator.pop(ctx, p.id),
            ),
        ],
      ),
    );
    if (project != null && mounted) {
      await act(ids, () => c.changeTasks(ids, project: project));
    }
  }

  Future<void> filterSheet() async {
    final f = c.filters;
    var status = f.status, sort = f.sort;
    var chosen = f.projects, people = f.assignees;
    await _raise<void>(
      context: context,
      cancel: w.cancel,
      title: w.filters,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, change) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CyberdeckSpacing.large,
          children: [
            LayoutBuilder(
              builder: (ctx, box) {
                final paired =
                    MediaQuery.sizeOf(ctx).width >= 600 &&
                    box.maxWidth / MediaQuery.textScalerOf(ctx).scale(1) >= 350;
                const gap = CyberdeckSpacing.large;
                final width = paired ? (box.maxWidth - gap) / 2 : box.maxWidth;
                return Wrap(
                  spacing: gap,
                  runSpacing: CyberdeckSpacing.regular,
                  children: [
                    SizedBox(
                      width: width,
                      child: CyberdeckSelect<TaskStatus>(
                        labelText: w.status,
                        value: status,
                        items: [
                          for (final s in TaskStatus.values)
                            CyberdeckSelectItem(
                              value: s,
                              label: Text(w.statusName(s)),
                            ),
                        ],
                        onChanged: (v) => change(() => status = v),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: CyberdeckSelect<TaskSort>(
                        labelText: w.sort,
                        value: sort,
                        items: [
                          for (final s in TaskSort.values)
                            CyberdeckSelectItem(
                              value: s,
                              label: Text(w.sortName(s)),
                            ),
                        ],
                        onChanged: (v) => change(() => sort = v),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: CyberdeckCheckboxGroup<String>(
                        labelText: w.project,
                        options: [for (final p in projects) p.id],
                        labelOf: c.projectName,
                        value: chosen,
                        onChanged: (v) => change(() => chosen = v),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: CyberdeckCheckboxGroup<String>(
                        labelText: w.assignee,
                        options: [for (final p in team) p.id],
                        labelOf: c.personName,
                        value: people,
                        onChanged: (v) => change(() => people = v),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
      actions: (close) => [
        CyberdeckButton.text(
          onPressed: () {
            reset();
            close();
          },
          child: Text(w.reset),
        ),
        CyberdeckButton.primary(
          onPressed: () {
            c.filter((f) {
              f.status = status;
              f.sort = sort;
              f.projects = chosen;
              f.assignees = people;
            });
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

/// One row's band of a data frame that runs the whole list. Each band draws
/// the frame taller than itself and keeps only its own height of it, so the
/// bands join into one frame with its cut corners only at the first and
/// last, while the rows still build one at a time as they scroll.
class _FrameBand extends StatelessWidget {
  const _FrameBand({
    super.key,
    required this.first,
    required this.last,
    required this.child,
  });
  final bool first, last;
  final Widget child;

  /// How far the frame runs past a band it is cut from: past its corners.
  static const double _reach = 48;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final colors = theme.colors;
    final cut = theme.shapeScheme.corners.radius(RawCorner.medium);
    return ClipRect(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: first ? 0 : -_reach,
            bottom: last ? 0 : -_reach,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: colors.surface,
                shape: BeveledRectangleBorder(
                  side: BorderSide(
                    color: colors.edge.withValues(alpha: 0.7),
                    width: theme.stroke,
                  ),
                  borderRadius: BorderRadius.all(Radius.circular(cut)),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(
              top: first ? CyberdeckSpacing.tight : 0,
              bottom: last ? CyberdeckSpacing.tight : 0,
            ),
            child: child,
          ),
        ],
      ),
    );
  }
}

/// A short task sheet (Filters, Move, Add entry): on a phone Cyberdeck's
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
  if (MediaQuery.sizeOf(context).width < CyberdeckMetrics.tabletWidth) {
    final root = Navigator.of(context, rootNavigator: true);
    return showCyberdeckBottomSheet<T>(
      context: context,
      title: Text(title),
      builder: (ctx) => SingleChildScrollView(child: builder(ctx)),
      footer: actions?.call(([result]) => root.pop(result)) ?? const [],
    );
  }
  return showCyberdeckDialog<T>(
    context: context,
    builder: (ctx) {
      final own =
          actions?.call(([result]) => Navigator.pop(ctx, result)) ??
          const <Widget>[];
      return CyberdeckDialog(
        title: Text(title),
        content: SingleChildScrollView(child: builder(ctx)),
        actions: [
          if (own.length > 1) ...own.take(own.length - 1),
          CyberdeckButton.text(
            onPressed: () => Navigator.pop(ctx),
            child: Text(cancel),
          ),
          if (own.isNotEmpty) own.last,
        ],
      );
    },
  );
}
