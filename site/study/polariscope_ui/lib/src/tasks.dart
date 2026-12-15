part of '../stint_polariscope.dart';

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
                  final sideBySide = PaneNotices.sideBySideAt(panes.maxWidth);
                  return RawListDetail<String>(
                    selectedItem: c.draft?.task.id,
                    onSelectedItemChanged: (id) {
                      if (id == null) c.openTask(null);
                    },
                    listWidth: 464.0,
                    listBuilder: (_) => notices.list(
                      sideBySide: sideBySide,
                      child: _Seam(shown: sideBySide, child: taskList()),
                    ),
                    detailRouteBuilder: (builder) =>
                        PolariscopePageRoute<void>(builder: builder),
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
                          child: PolariscopeStatusView(
                            icon: const PolariscopeIcon(PolariscopeIcons.file),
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

  Widget taskList() {
    final f = c.filters, result = c.visible;
    final noMatches = c.data.tasks.isNotEmpty && f.active;
    final barKeys = [
      glyphKey(PolariscopeIcons.refresh, w.refresh, c.refresh, flat: true),
      command,
    ];
    final controls = <Widget>[
      PolariscopeSearchField(
        controller: search,
        hintText: w.titleOrId,
        semanticLabel: w.search,
        onChanged: (v) => c.filter((f) => f.search = v),
      ),
      // Side by side while each key's words fit its half on one line.
      StintPair(
        first: PolariscopeButton(
          icon: const PolariscopeIcon(PolariscopeIcons.filter),
          onPressed: filterSheet,
          child: Text(
            f.count == 0 ? w.filters : '${w.filters} (${w.number(f.count)})',
          ),
        ),
        second: PolariscopeButton(
          icon: PolariscopeIcon(
            c.selecting ? PolariscopeIcons.close : PolariscopeIcons.success,
          ),
          onPressed: () => c.toggleSelection(),
          child: Text(c.selecting ? w.stopSelecting : w.select),
        ),
        spacing: 8.0,
        runSpacing: 6.0,
      ),
      if (f.count > 0)
        RawChipGroup(
          spacing: 8.0,
          runSpacing: 8.0,
          children: [
            if (f.status != TaskStatus.all)
              PolariscopeChip(
                label: w.statusName(f.status),
                selected: true,
                onSelected: (_) => c.filter((f) => f.status = TaskStatus.all),
              ),
            for (final id in f.projects)
              PolariscopeChip(
                label: c.projectName(id),
                selected: true,
                onSelected: (_) =>
                    c.filter((f) => f.projects = {...f.projects}..remove(id)),
              ),
            for (final id in f.assignees)
              PolariscopeChip(
                label: c.personName(id),
                selected: true,
                onSelected: (_) =>
                    c.filter((f) => f.assignees = {...f.assignees}..remove(id)),
              ),
          ],
        ),
      if (c.selecting)
        Wrap(
          spacing: 8.0,
          runSpacing: 6.0,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            PolariscopeBadge(
              label: w.selected(c.selected.length),
              tone: PolariscopeTone.info,
            ),
            PolariscopeToolbar(
              semanticLabel: w.actions,
              children: [
                glyphKey(
                  PolariscopeIcons.list,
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
    final empty = PolariscopeStatusView(
      icon: PolariscopeIcon(
        noMatches ? PolariscopeIcons.search : PolariscopeIcons.success,
      ),
      title: Text(noMatches ? w.noMatches : w.noTasks),
      message: Text(noMatches ? w.searchHelp : w.allClear),
      actions: [
        if (noMatches)
          PolariscopeButton(onPressed: reset, child: Text(w.reset)),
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
        PolariscopeRefreshIndicator(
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
      PolariscopeRefreshIndicator(
        onRefresh: c.refresh,
        child: LayoutBuilder(
          builder: (_, box) {
            final room = math
                .max(0.0, math.min(box.maxWidth - 2 * margin, _reading))
                .floorToDouble();
            return CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverPadding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    margin,
                    phone ? 8 : margin,
                    box.maxWidth - margin - room,
                    (phone ? 16 : margin) +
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
    Widget tile = PolariscopeListTile(
      leading: ExcludeSemantics(
        // One box for either mark, so the titles keep their edge.
        child: _Lead(
          size: 24,
          child: c.selecting
              ? ExcludeFocus(
                  child: IgnorePointer(
                    child: PolariscopeCheckbox(
                      value: selected,
                      onChanged: (_) {},
                    ),
                  ),
                )
              : PolariscopeAvatar(initials: _initials(person)),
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
    if (c.selecting) {
      tile = MergeSemantics(
        child: Semantics(checked: selected, child: tile),
      );
    }
    // Swipe actions merge their child's semantics. Keep the row's own menu
    // key beside the swipe target so screen readers can open it.
    return Row(
      children: [
        Expanded(
          child: PolariscopeSwipeActions(
            endActions: [
              PolariscopeSwipeAction(
                label: t.done ? w.reopen : w.complete,
                onPressed: () =>
                    act(ids, () => c.changeTasks(ids, done: !t.done)),
              ),
              PolariscopeSwipeAction(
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
            padding: const EdgeInsetsDirectional.only(end: 4),
            child: rowActions(t),
          ),
      ],
    );
  }

  /// What can be done with the tasks [ids]: a row's menu and the toolbar over
  /// the picked rows offer the same.
  List<({PolariscopeIconData glyph, String label, VoidCallback run})> acts(
    Set<String> ids,
  ) {
    final done =
        ids.isNotEmpty &&
        c.data.tasks.where((t) => ids.contains(t.id)).every((t) => t.done);
    return [
      (
        glyph: PolariscopeIcons.success,
        label: done ? w.reopen : w.complete,
        run: () => act(ids, () => c.changeTasks(ids, done: !done)),
      ),
      (glyph: PolariscopeIcons.folder, label: w.move, run: () => move(ids)),
      (glyph: PolariscopeIcons.trash, label: w.delete, run: () => remove(ids)),
    ];
  }

  Widget rowActions(Task task) {
    final name = '${w.actions}${w.dot}${task.id}';
    return PolariscopeMenu(
      semanticLabel: w.actions,
      entries: [
        for (final act in acts({task.id})) ...[
          // Delete is the loss: its row stands apart, in the danger colour.
          if (act.label == w.delete) PolariscopeMenuEntry.divider(),
          PolariscopeMenuEntry(
            label: act.label,
            isDestructiveAction: act.label == w.delete,
            onPressed: act.run,
          ),
        ],
      ],
      builder: (_, anchor) => PolariscopeTooltip(
        message: name,
        child: PolariscopeIconButton(
          icon: const PolariscopeIcon(PolariscopeIcons.more),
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
    showPolariscopeToast(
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
            PolariscopeListTile(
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

  Future<void> filterSheet() async {
    final f = c.filters;
    var status = f.status, sort = f.sort;
    var chosen = f.projects, people = f.assignees;
    await _raise<void>(
      context: context,
      cancel: w.cancel,
      title: w.filters,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, change) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StintColumns(
                minWidth: 160 * em,
                spacing: 10.0,
                children: [
                  PolariscopeSelect<TaskStatus>(
                    label: w.status,
                    value: status,
                    items: [
                      for (final s in TaskStatus.values)
                        PolariscopeSelectItem(value: s, label: w.statusName(s)),
                    ],
                    onChanged: (v) => change(() => status = v),
                  ),
                  PolariscopeSelect<TaskSort>(
                    label: w.sort,
                    value: sort,
                    items: [
                      for (final s in TaskSort.values)
                        PolariscopeSelectItem(value: s, label: w.sortName(s)),
                    ],
                    onChanged: (v) => change(() => sort = v),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              StintColumns(
                minWidth: 160 * em,
                spacing: 10.0,
                children: [
                  PolariscopeCheckboxGroup<String>(
                    legendText: w.project,
                    options: [for (final p in projects) p.id],
                    labelOf: (id) =>
                        w.text(projects.firstWhere((p) => p.id == id).name),
                    value: chosen,
                    onChanged: (v) => change(() => chosen = v),
                  ),
                  PolariscopeCheckboxGroup<String>(
                    legendText: w.assignee,
                    options: [for (final p in team) p.id],
                    labelOf: (id) =>
                        w.text(team.firstWhere((p) => p.id == id).name),
                    value: people,
                    onChanged: (v) => change(() => people = v),
                  ),
                ],
              ),
            ],
          );
        },
      ),
      actions: (close) => [
        PolariscopeButton.text(
          onPressed: () {
            reset();
            close();
          },
          child: Text(w.reset),
        ),
        PolariscopeButton.primary(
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

/// The list pane beside its detail: a hairline at its end, as the side
/// column draws its own.
class _Seam extends StatelessWidget {
  const _Seam({required this.shown, required this.child});
  final bool shown;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!shown) return child;
    final c = PolariscopeTheme.of(context).colors;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: BorderDirectional(end: BorderSide(color: c.rule)),
      ),
      child: child,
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

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: first ? 0 : 6),
    child: PolariscopeCard(padding: const EdgeInsets.all(4), child: child),
  );
}

/// A short task sheet (Filters, Move, Add entry): on a phone Polariscope's sheet
/// from the foot; from 600 px a dialog in the middle of the window, as Sign
/// out is. [actions] (the main one last, each given `close`) stand at its
/// end, where Polariscope puts a sheet's footer and a dialog's actions; a dialog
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
    return showPolariscopeBottomSheet<T>(
      context: context,
      title: Text(title),
      builder: builder,
      footer: actions?.call(([result]) => root.pop(result)) ?? const [],
    );
  }
  return showPolariscopeDialog<T>(
    context: context,
    builder: (ctx) {
      final own =
          actions?.call(([result]) => Navigator.pop(ctx, result)) ??
          const <Widget>[];
      return PolariscopeDialog(
        title: Text(title),
        content: builder(ctx),
        actions: [
          if (own.length > 1) ...own.take(own.length - 1),
          PolariscopeButton.text(
            onPressed: () => Navigator.pop(ctx),
            child: Text(cancel),
          ),
          if (own.isNotEmpty) own.last,
        ],
      );
    },
  );
}
