part of '../stint_hologram.dart';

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
                final sideBySide = PaneNotices.sideBySideAt(panes.maxWidth);
                return RawListDetail<String>(
                  selectedItem: c.draft?.task.id,
                  onSelectedItemChanged: (id) {
                    if (id == null) c.openTask(null);
                  },
                  listWidth: 462,
                  // Side by side, a rule runs the window's height between
                  // the panes.
                  listBuilder: (_) => notices.list(
                    sideBySide: sideBySide,
                    child: sideBySide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(child: taskList()),
                              const HologramDivider.vertical(space: 1),
                            ],
                          )
                        : taskList(),
                  ),
                  detailRouteBuilder: (builder) =>
                      HologramPageRoute<void>(builder: builder),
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
                  emptyDetailBuilder: (_) => _Screen(
                    topBar: HologramAppBar(title: Text(w.taskDetail)),
                    scroll: false,
                    body: _centred(
                      Visibility(
                        visible: c.hasRowToOpen,
                        child: HologramStatusView(
                          icon: const Icon(LucideIcons.clipboardList),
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
    final topBar = HologramAppBar(
      title: Text(w.tasks),
      actions: [glyphKey(LucideIcons.refreshCw, w.refresh, c.refresh), command],
    );
    Widget chip(String label, VoidCallback clear) => HologramChip(
      label: Text(label),
      icon: const Icon(LucideIcons.x),
      selected: true,
      onSelected: (_) => clear(),
    );
    final controls = <Widget>[
      Semantics(
        label: w.search,
        child: HologramSearchField(
          controller: search,
          hintText: w.titleOrId,
          onChanged: (v) => c.filter((f) => f.search = v),
        ),
      ),
      // Side by side while each key's words fit its half on one line.
      StintPair(
        first: HologramButton(
          icon: const Icon(LucideIcons.listFilter),
          onPressed: filterSheet,
          child: Text(
            f.count == 0 ? w.filters : '${w.filters} (${w.number(f.count)})',
          ),
        ),
        second: HologramButton(
          icon: Icon(c.selecting ? LucideIcons.x : LucideIcons.squareCheck),
          onPressed: () => c.toggleSelection(),
          child: Text(c.selecting ? w.stopSelecting : w.select),
        ),
        spacing: 8,
        runSpacing: 8,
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
        ? HologramStatusView(
            icon: const Icon(LucideIcons.searchX),
            title: Text(w.noMatches),
            message: Text(w.searchHelp),
            actions: [HologramButton(onPressed: reset, child: Text(w.reset))],
          )
        : HologramStatusView(
            icon: const Icon(LucideIcons.partyPopper),
            tone: HologramTone.success,
            title: Text(w.noTasks),
            message: Text(w.allClear),
          );
    if (c.state != DataState.ready) {
      return HologramRefreshIndicator(
        onRefresh: c.refresh,
        child: _Screen(
          topBar: topBar,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [...controls, dataBody(() => empty)],
          ),
        ),
      );
    }
    // The rows build as they scroll into view, standing in the room with a
    // rule between them; a picked or open row is lit.
    return HologramRefreshIndicator(
      onRefresh: c.refresh,
      child: _Screen(
        topBar: topBar,
        scroll: false,
        body: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  ...controls,
                  // An empty list stands in the same page as a full one, so
                  // the search field the reader is typing in stays put
                  // (rebuilt elsewhere, it would lose the keys on the web).
                  if (result.isEmpty)
                    empty
                  else
                    HologramSectionHeader(Text(w.totalTasks(result.length))),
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
            const SliverToBoxAdapter(child: SizedBox(height: 96)),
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
      spacing: 8,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              liveRegion: true,
              child: HologramChip(
                label: Text(w.selected(c.selected.length)),
                tone: HologramTone.info,
              ),
            ),
            HologramButton.text(
              onPressed: c.selectResults,
              child: Text(w.selectAll),
            ),
          ],
        ),
        HologramToolbar(
          semanticLabel: w.actions,
          // What the pane has no room for goes under More.
          overflowBuilder: (_, hidden) => HologramMenu(
            semanticLabel: w.more,
            entries: [
              for (final i in hidden)
                if (c.selected.isEmpty)
                  RawMenuEntry(label: items[i].label, leading: items[i].leading)
                else
                  items[i],
            ],
            builder: (_, anchor) => HologramIconButton(
              icon: const Icon(LucideIcons.ellipsis),
              semanticLabel: w.more,
              onPressed: anchor.toggle,
            ),
          ),
          children: [
            for (final item in items)
              HologramButton(
                icon: item.leading,
                isDestructiveAction: item.isDestructiveAction,
                onPressed: c.selected.isEmpty ? null : item.onPressed,
                child: Text(item.label),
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
    Widget tile = HologramListRow(
      leading: ExcludeSemantics(
        child: c.selecting
            ? _Lead(
                child: HologramCheckIndicator(
                  value: selected,
                  states: const <WidgetState>{},
                ),
              )
            : _Avatar(id: t.assignee, name: c.personName(t.assignee)),
      ),
      // A task's name wraps rather than lose its end.
      title: Text(w.text(t.title), maxLines: 4),
      subtitle: Text(
        '${c.projectName(t.project)}${w.dot}${w.shortDate(t.due)}',
      ),
      // Room for the actions key, laid over the row's end below.
      trailing: c.selecting ? null : const SizedBox(width: 28),
      selected: selected,
      onTap: () => c.selecting ? c.toggleSelection(t.id) : open(t),
    );
    if (c.selecting) {
      tile = MergeSemantics(
        child: Semantics(checked: selected, child: tile),
      );
    }
    final swipe = HologramSwipeActions(
      endActions: [
        HologramSwipeAction(
          label: t.done ? w.reopen : w.complete,
          onPressed: () => act(ids, () => c.changeTasks(ids, done: !t.done)),
        ),
        HologramSwipeAction(
          label: w.delete,
          isDestructiveAction: true,
          onPressed: () => remove(ids),
        ),
      ],
      // A row with onTap is one button and takes in what it holds, so the
      // actions key is laid over the row's end, its own node: inside the
      // row's light when it is chosen, and it slides with the row.
      child: c.selecting
          ? tile
          : Stack(
              alignment: AlignmentDirectional.centerEnd,
              children: [
                tile,
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 4),
                  child: actions(ids, t.id),
                ),
              ],
            ),
    );
    final row = swipe;
    if (!rule) return row;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [row, const HologramDivider(space: 1)],
    );
  }

  List<RawMenuEntry> _items(Set<String> ids) {
    final done =
        ids.isNotEmpty &&
        c.data.tasks.where((t) => ids.contains(t.id)).every((t) => t.done);
    return [
      RawMenuEntry(
        label: done ? w.reopen : w.complete,
        leading: Icon(done ? LucideIcons.rotateCcw : LucideIcons.check),
        onPressed: () => act(ids, () => c.changeTasks(ids, done: !done)),
      ),
      RawMenuEntry(
        label: w.move,
        leading: const Icon(LucideIcons.folderInput),
        onPressed: () => move(ids),
      ),
      // Delete is the loss: its row speaks in the danger light.
      RawMenuEntry(
        label: w.delete,
        leading: const Icon(LucideIcons.trash2),
        isDestructiveAction: true,
        onPressed: () => remove(ids),
      ),
    ];
  }

  Widget actions(Set<String> ids, String label) {
    final name = '${w.actions}${w.dot}$label';
    return HologramMenu(
      semanticLabel: w.actions,
      entries: _items(ids),
      builder: (_, anchor) => HologramTooltip(
        message: name,
        child: HologramIconButton(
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
    showHologramToast(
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
            HologramListRow(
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
    var chosen = f.projects, people = f.assignees;
    await _raise<void>(
      context: context,
      cancel: w.cancel,
      title: w.filters,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, change) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _section,
          children: [
            LayoutBuilder(
              builder: (ctx, box) {
                final paired =
                    MediaQuery.sizeOf(ctx).width >= 600 &&
                    box.maxWidth / MediaQuery.textScalerOf(ctx).scale(1) >= 350;
                const gap = _section;
                final width = paired ? (box.maxWidth - gap) / 2 : box.maxWidth;
                return Wrap(
                  spacing: gap,
                  runSpacing: 16,
                  children: [
                    SizedBox(
                      width: width,
                      child: HologramSelect<TaskStatus>(
                        labelText: w.status,
                        value: status,
                        items: [
                          for (final s in TaskStatus.values)
                            HologramSelectItem(
                              value: s,
                              label: w.statusName(s),
                            ),
                        ],
                        onChanged: (v) => change(() => status = v),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: HologramSelect<TaskSort>(
                        labelText: w.sort,
                        value: sort,
                        items: [
                          for (final s in TaskSort.values)
                            HologramSelectItem(value: s, label: w.sortName(s)),
                        ],
                        onChanged: (v) => change(() => sort = v),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: _checks(
                        legend: w.project,
                        options: [for (final p in projects) p.id],
                        labelOf: c.projectName,
                        value: chosen,
                        onChanged: (v) => change(() => chosen = v),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: _checks(
                        legend: w.assignee,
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
        HologramButton.text(
          onPressed: () {
            reset();
            close();
          },
          child: Text(w.reset),
        ),
        HologramButton.primary(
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

/// A short task sheet (Filters, Move, Add entry): on a phone Hologram's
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
  if (MediaQuery.sizeOf(context).width < 600) {
    final root = Navigator.of(context, rootNavigator: true);
    return showHologramBottomSheet<T>(
      context: context,
      title: Text(title),
      builder: (ctx) => SingleChildScrollView(child: builder(ctx)),
      footer: actions?.call(([result]) => root.pop(result)) ?? const [],
    );
  }
  return showHologramDialog<T>(
    context: context,
    builder: (ctx) {
      final own =
          actions?.call(([result]) => Navigator.pop(ctx, result)) ??
          const <Widget>[];
      return HologramDialog(
        title: Text(title),
        content: SingleChildScrollView(child: builder(ctx)),
        actions: [
          if (own.length > 1) ...own.take(own.length - 1),
          HologramButton.text(
            onPressed: () => Navigator.pop(ctx),
            child: Text(cancel),
          ),
          if (own.isNotEmpty) own.last,
        ],
      );
    },
  );
}

/// A group of checks under [legend], one a choice of [options], [value] the
/// ones checked.
Widget _checks({
  required String legend,
  required List<String> options,
  required String Function(String id) labelOf,
  required Set<String> value,
  required ValueChanged<Set<String>> onChanged,
}) => HologramCheckboxGroup(
  legendText: legend,
  children: [
    for (final id in options)
      HologramCheckbox(
        value: value.contains(id),
        label: Text(labelOf(id)),
        onChanged: (on) =>
            onChanged(on == true ? {...value, id} : value.difference({id})),
      ),
  ],
);
