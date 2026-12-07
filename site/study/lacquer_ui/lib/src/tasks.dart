part of '../stint_lacquer.dart';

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
                      MaterialPageRoute<void>(builder: builder),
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
                  emptyDetailBuilder: (_) => LacquerScreen(
                    topBar: LacquerAppBar(title: Text(w.taskDetail)),
                    scroll: false,
                    body: _centred(
                      Visibility(
                        visible: c.hasRowToOpen,
                        child: LacquerStatusView(
                          status: LacquerStatus.empty,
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
    final topBar = LacquerAppBar(
      title: Text(w.tasks),
      actions: [glyphKey(LucideIcons.refreshCw, w.refresh, c.refresh), command],
    );
    Widget chip(String label, VoidCallback clear) => LacquerChip(
      label: Text(label),
      selected: true,
      onSelected: (_) => clear(),
    );
    final controls = <Widget>[
      Semantics(
        label: w.search,
        child: LacquerSearchField(
          controller: search,
          hintText: w.search,
          onChanged: (v) => c.filter((f) => f.search = v),
        ),
      ),
      // Side by side while each key's words fit its half on one line.
      StintPair(
        first: LacquerButton(
          icon: const Icon(LucideIcons.listFilter),
          onPressed: filterSheet,
          child: Text(
            f.count == 0 ? w.filters : '${w.filters} (${w.number(f.count)})',
          ),
        ),
        second: LacquerButton(
          icon: Icon(c.selecting ? LucideIcons.x : LucideIcons.squareCheck),
          onPressed: () => c.toggleSelection(),
          child: Text(c.selecting ? w.stopSelecting : w.select),
        ),
        spacing: LacquerSpacing.small,
        runSpacing: LacquerSpacing.small,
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
            if (f.project.isNotEmpty)
              chip(
                c.projectName(f.project),
                () => c.filter((f) => f.project = ''),
              ),
            if (f.assignee.isNotEmpty)
              chip(
                c.personName(f.assignee),
                () => c.filter((f) => f.assignee = ''),
              ),
          ],
        ),
      if (c.selecting)
        RawChipGroup(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            LacquerTag(
              Text(w.selected(c.selected.length)),
              tone: LacquerTone.info,
            ),
            glyphKey(LucideIcons.listChecks, w.selectAll, c.selectResults),
            if (c.selected.isNotEmpty)
              actions(c.selected, w.selected(c.selected.length)),
          ],
        ),
    ];
    final empty = noMatches
        ? LacquerStatusView(
            status: LacquerStatus.empty,
            icon: Icon(LucideIcons.searchX),
            title: Text(w.noMatches),
            message: Text(w.searchHelp),
            actions: [LacquerButton(onPressed: reset, child: Text(w.reset))],
          )
        : LacquerStatusView(
            status: LacquerStatus.empty,
            icon: Icon(LucideIcons.partyPopper),
            title: Text(w.noTasks),
            message: Text(w.allClear),
          );
    if (c.state != DataState.ready) {
      return LacquerPullToRefresh(
        onRefresh: c.refresh,
        child: LacquerScreen(
          topBar: topBar,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: LacquerSpacing.regular,
            children: [...controls, dataBody(() => empty)],
          ),
        ),
      );
    }
    // The rows build as they scroll into view, on the lacquer with a hairline
    // between them, as a list group sets its rows.
    return LacquerPullToRefresh(
      onRefresh: c.refresh,
      child: LacquerScreen(
        topBar: topBar,
        scroll: false,
        body: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: LacquerSpacing.regular,
                children: [
                  ...controls,
                  // An empty list stands in the same page as a full one, so
                  // the search field the reader is typing in stays put
                  // (rebuilt elsewhere, it would lose the keys on the web).
                  if (result.isEmpty)
                    empty
                  else
                    LacquerSectionHeader(Text(w.totalTasks(result.length))),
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
              child: SizedBox(height: LacquerSpacing.large),
            ),
          ],
        ),
      ),
    );
  }

  Widget _taskRow(Task t, bool rule) {
    final ids = {t.id};
    final selected = c.selecting
        ? c.selected.contains(t.id)
        : c.draft?.task.id == t.id;
    Widget tile = LacquerListTile(
      leading: ExcludeSemantics(
        child: c.selecting
            ? _Lead(
                child: LacquerCheckIndicator(
                  value: selected,
                  states: const <WidgetState>{},
                ),
              )
            : _Avatar(id: t.assignee, name: c.personName(t.assignee)),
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
    final swipe = LacquerSwipeRow(
      endActions: [
        LacquerSwipeAction(
          label: Text(t.done ? w.reopen : w.complete),
          onPressed: () => act(ids, () => c.changeTasks(ids, done: !t.done)),
        ),
        LacquerSwipeAction(
          label: Text(w.delete),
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
        : Row(
            children: [
              Expanded(child: swipe),
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  end: LacquerSpacing.regular,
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
          bottom: BorderSide(color: LacquerTheme.of(context).colors.line),
        ),
      ),
      child: row,
    );
  }

  Widget actions(Set<String> ids, String label) {
    final done = c.data.tasks
        .where((t) => ids.contains(t.id))
        .every((t) => t.done);
    final name = '${w.actions}${w.dot}$label';
    return LacquerMenu(
      semanticLabel: w.actions,
      items: [
        LacquerMenuItem(
          label: Text(done ? w.reopen : w.complete),
          icon: Icon(done ? LucideIcons.rotateCcw : LucideIcons.check),
          onPressed: () => act(ids, () => c.changeTasks(ids, done: !done)),
        ),
        LacquerMenuItem(
          label: Text(w.move),
          icon: Icon(LucideIcons.folderInput),
          onPressed: () => move(ids),
        ),
        // Delete is the loss: its row is printed in the danger ink.
        LacquerMenuItem(
          label: Text(w.delete),
          icon: Icon(LucideIcons.trash2),
          isDestructiveAction: true,
          onPressed: () => remove(ids),
        ),
      ],
      builder: (_, toggle, _) => LacquerTooltip(
        message: name,
        child: LacquerIconButton(
          icon: const Icon(LucideIcons.ellipsis),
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
    showLacquerToast(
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
      builder: (ctx) => LacquerListGroup(
        children: [
          for (final p in projects)
            LacquerListTile(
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

  Future<void> filterSheet() async {
    final f = c.filters;
    var status = f.status, sort = f.sort;
    var project = f.project, assignee = f.assignee;
    await _raise<void>(
      context: context,
      cancel: w.cancel,
      title: w.filters,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, change) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: LacquerSpacing.large,
          children: [
            LayoutBuilder(
              builder: (ctx, box) {
                final paired =
                    MediaQuery.sizeOf(ctx).width >= 600 &&
                    box.maxWidth / MediaQuery.textScalerOf(ctx).scale(1) >= 350;
                const gap = LacquerSpacing.regular;
                final width = paired ? (box.maxWidth - gap) / 2 : box.maxWidth;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    SizedBox(
                      width: width,
                      child: LacquerSelect<TaskStatus>(
                        labelText: w.status,
                        value: status,
                        items: [
                          for (final s in TaskStatus.values)
                            LacquerSelectItem(
                              value: s,
                              label: Text(w.statusName(s)),
                            ),
                        ],
                        onChanged: (v) => change(() => status = v),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: LacquerSelect<String>(
                        labelText: w.project,
                        value: project,
                        items: [
                          LacquerSelectItem(value: '', label: Text(w.all)),
                          for (final p in projects)
                            LacquerSelectItem(
                              value: p.id,
                              label: Text(w.text(p.name)),
                            ),
                        ],
                        onChanged: (v) => change(() => project = v),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: LacquerSelect<String>(
                        labelText: w.assignee,
                        value: assignee,
                        items: [
                          LacquerSelectItem(value: '', label: Text(w.all)),
                          for (final p in team)
                            LacquerSelectItem(
                              value: p.id,
                              label: Text(w.text(p.name)),
                            ),
                        ],
                        onChanged: (v) => change(() => assignee = v),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: LacquerSelect<TaskSort>(
                        labelText: w.sort,
                        value: sort,
                        items: [
                          for (final s in TaskSort.values)
                            LacquerSelectItem(
                              value: s,
                              label: Text(w.sortName(s)),
                            ),
                        ],
                        onChanged: (v) => change(() => sort = v),
                      ),
                    ),
                  ],
                );
              },
            ),
            Wrap(
              spacing: LacquerSpacing.small,
              runSpacing: LacquerSpacing.small,
              children: [
                LacquerButton.primary(
                  onPressed: () {
                    c.filter((f) {
                      f.status = status;
                      f.sort = sort;
                      f.project = project;
                      f.assignee = assignee;
                    });
                    Navigator.pop(ctx);
                  },
                  child: Text(w.apply),
                ),
                LacquerButton.text(
                  onPressed: () {
                    reset();
                    Navigator.pop(ctx);
                  },
                  child: Text(w.reset),
                ),
              ],
            ),
          ],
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

/// A short task sheet (Filters, Move, Add entry): on a phone Lacquer's
/// sheet from the foot of the screen; from 600 px a dialog in the middle of
/// the window, as Start a timer and Sign out are.
Future<T?> _raise<T>({
  required BuildContext context,
  required String title,
  required String cancel,
  required WidgetBuilder builder,
}) {
  if (MediaQuery.sizeOf(context).width < _tabletWidth) {
    return showLacquerBottomSheet<T>(
      context: context,
      title: Text(title),
      builder: builder,
    );
  }
  return showLacquerDialog<T>(
    context: context,
    builder: (ctx) => LacquerDialog(
      title: Text(title),
      content: builder(ctx),
      actions: [
        LacquerButton.text(
          onPressed: () => Navigator.pop(ctx),
          child: Text(cancel),
        ),
      ],
    ),
  );
}
