part of '../stint_liquid_glass_design.dart';

/// A sheet of choices on show: its title, what can be chosen with words under each, the one chosen, and a field to find one.
class _Choice {
  _Choice(this.title, this.values, this.subtitles, this.value, this.searchable);
  final String title;
  final Map<Object?, String> values, subtitles;
  final Object? value;
  final bool searchable;
  final done = Completer<Object?>();
  String query = '';
}

/// The page opens with the open tasks, which is no filter: what counts is what differs from that.
extension _Differing on TaskFilters {
  /// How many filters are on.
  // With `this`: a bare `projects` here is Stint's list of projects.
  int get differing => (status == TaskStatus.open ? 0 : 1) + this.projects.length + assignees.length + labels.length;

  /// Whether they or a search leave tasks out.
  bool get narrows => differing > 0 || search.trim().isNotEmpty;

  /// Back to what the page opens with.
  void clear() {
    reset();
    status = TaskStatus.open;
  }
}

// The column a table's rows go by: the one a heading was pressed for, else the one the list itself is sorted by.
extension _TaskOrder on TaskTable {
  String? get column => sortColumn ?? _own;

  String? get _own => switch (c.filters.sort) {
    TaskSort.due => 'due',
    TaskSort.title => 'title',
    TaskSort.priority => null,
  };

  // Done tasks go back from the latest.
  bool get up => sortColumn != null ? ascending : !(column == 'due' && c.filters.status == TaskStatus.done);

  // A press on the list's own column turns the rows over. Any other also goes back to the list's order, after both ways.
  void press(String id) => id == _own && id == column ? sortBy(id, up ? RawSortDirection.descending : RawSortDirection.ascending) : sort(id);
}

extension _Tasks on _Desk {
  /// Asks for one of [values] on a sheet, as iOS pushes a list of choices with a search field: the chosen one checked.
  Future<T?> choose<T>(String title, Map<T, String> values, {Map<T, String> subtitles = const {}, T? value, bool searchable = false}) async {
    final asked = _Choice(title, values, subtitles, value, searchable);
    redraw(() => choice = shownChoice = asked);
    final chosen = await asked.done.future;
    return chosen as T?;
  }

  void _chosen(Object? value) {
    final asked = choice;
    if (asked == null) return;
    redraw(() => choice = null);
    if (!asked.done.isCompleted) asked.done.complete(value);
  }

  Widget choiceSheet(Widget child) => GlassSheet(
    open: choice != null,
    onOpenChanged: (open) {
      if (!open) _chosen(null);
    },
    heights: sheetHeights(const [.62, 1]),
    card: _mac(context) ? _macCard(400, 460) : const Size(580, 660),
    grouped: true,
    semanticLabel: shownChoice?.title,
    content: (context) {
      final asked = shownChoice;
      if (asked == null) return const SizedBox.shrink();
      return StatefulBuilder(
        builder: (context, setSheet) {
          final query = asked.query.trim().toLowerCase();
          final matches = asked.values.entries.where((e) => e.value.toLowerCase().contains(query)).toList();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _sheetBar(asked.title, leading: barButton(w.cancel, CupertinoIcons.xmark, () => _chosen(null))),
              if (asked.searchable)
                Padding(
                  padding: _sides(context).copyWith(top: 4, bottom: 12),
                  child: GlassSearchField(
                    hintText: w.search,
                    onChanged: (v) => setSheet(() => asked.query = v),
                    onSubmitted: (_) {
                      if (matches.length == 1) _chosen(matches.single.key);
                    },
                  ),
                ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    GlassListSection(
                      children: [
                        if (matches.isEmpty) GlassListRow(title: Text(w.noMatches)),
                        for (final e in matches)
                          GlassListRow(
                            title: Text(e.value),
                            subtitle: switch (asked.subtitles[e.key]) {
                              final s? => Text(s),
                              null => null,
                            },
                            accessory: e.key == asked.value ? GlassRowAccessory.checkmark : GlassRowAccessory.none,
                            onTap: () => _chosen(e.key),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      );
    },
    child: child,
  );

  /// The bar along the top of a sheet: a key at its start, the title in the middle, a key at its end.
  Widget _sheetBar(String title, {Widget? leading, Widget? trailing}) => Padding(
    padding: _mac(context) ? const EdgeInsets.fromLTRB(12, 12, 12, 8) : const EdgeInsets.fromLTRB(16, 14, 16, 8),
    child: SizedBox(
      height: _mac(context) ? math.max(36, MediaQuery.textScalerOf(context).scale(20)) : 44,
      child: NavigationToolbar(
        leading: leading,
        middle: Semantics(
          header: true,
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _mac(context) ? _Mac.name : const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
        ),
        trailing: trailing,
      ),
    ),
  );

  /// The search is the list's too.
  void clearFilters() {
    search.clear();
    c.filter((f) => f.clear());
  }

  Widget tasks() {
    final scroll = scrolls[Place.tasks]!;
    final f = c.filters, on = f.differing;
    // A wide window: Filters in a popover under their key, and the table when the layout asks for it, as Stint's other editions there.
    final wide = MediaQuery.sizeOf(context).shortestSide >= 600, table = wide && c.taskLayout == TaskLayout.table;
    // Its name says how many are on, as Filters' row in More does; the badge's own count is left out of what is heard, so it isn't heard twice.
    final filters = GlassBarItem(
      icon: ExcludeSemantics(
        child: GlassBadge(count: on, child: const Icon(CupertinoIcons.line_horizontal_3_decrease)),
      ),
      semanticLabel: on == 0 ? w.filters : '${w.filters}, ${w.filtersOn(on)}',
      onPressed: wide ? () => redraw(() => filtersShown = true) : openFilters,
    );
    final select = GlassBarItem(
      icon: const Icon(CupertinoIcons.checkmark_circle),
      semanticLabel: w.select,
      onPressed: c.state == DataState.ready ? () => c.toggleSelection() : null,
    );
    final keys = [filters, select, GlassBarItem(icon: const Icon(CupertinoIcons.plus), semanticLabel: w.newTask, onPressed: newTask)], kept = keysKept(context);
    // The keys that don't fit, from the end, in More, on the same glass as those that do; its menu comes out of that glass, as iPadOS's More
    // does. Filters there says how many are on, which its badge said in the bar (iPadOS loses the count there).
    final more = GlassBarItem.menu(
      icon: const Icon(CupertinoIcons.ellipsis),
      semanticLabel: w.more,
      menu: [
        if (kept < 1)
          GlassMenuItem(
            label: w.filters,
            subtitle: on == 0 ? null : w.filtersOn(on),
            icon: const Icon(CupertinoIcons.line_horizontal_3_decrease),
            onSelected: () => redraw(() => filtersShown = true),
          ),
        if (kept < 2) GlassMenuItem(label: w.select, icon: const Icon(CupertinoIcons.checkmark_circle), onSelected: c.state == DataState.ready ? () => c.toggleSelection() : null),
        GlassMenuItem(label: w.newTask, icon: const Icon(CupertinoIcons.plus), onSelected: newTask),
      ],
    );
    return page(
      scroll: scroll,
      // In Select mode the title says how many are picked, as Mail's does.
      title: c.selecting ? w.selected(c.selected.length) : w.place(Place.tasks),
      trailing: c.selecting
          // Ends Select mode with iOS 26's tinted check, which holds its size at any text size.
          ? [
              GlassButtonGroup(
                tint: _Ink.accent(context),
                items: [GlassBarItem(icon: const Icon(CupertinoIcons.checkmark), semanticLabel: w.stopSelecting, onPressed: () => c.toggleSelection())],
              ),
            ]
          : searchOpen(context)
          // The folded search opened: its field alone at the bar's end.
          ? [SizedBox(width: 280, child: _searchField())]
          : wide
          // On a wide window the keys share one glass, and the search is in the bar at its end (36 high in a capsule of 44
          // at the top; the field 240 by 44, 10 from the edge), or a key where the tabs along the top leave too little room; with less room still,
          // the keys go into More from the end.
          ? [
              // With Filters in More too, their popover comes from it.
              _filtersPopover(
                // Measured with all three in it, which is what decides how many fit.
                _Measured(
                  onSize: kept == 3 ? (size) => _measured(keys: size.width) : (_) {},
                  child: GlassButtonGroup(items: [...keys.take(kept), if (kept < 3) more]),
                ),
              ),
              if (searchFolds(context))
                GlassButtonGroup(
                  items: [
                    GlassBarItem(
                      icon: const _SearchGlyph(),
                      semanticLabel: w.search,
                      onPressed: () {
                        redraw(() => barSearch = true);
                        WidgetsBinding.instance.addPostFrameCallback((_) => searchFocus.requestFocus());
                      },
                    ),
                  ],
                )
              else
                SizedBox(width: 240, child: _searchField()),
            ]
          : [
              GlassButtonGroup(items: [filters, select]),
              barButton(w.newTask, CupertinoIcons.plus, newTask),
            ],
      body: (room) => table
          ? data(() => _taskTable(scroll, room))
          : data(() {
              final shown = c.visible;
              return GlassRefreshControl(
                onRefresh: c.refresh,
                semanticLabel: w.refresh,
                // The gap opens under the bar's row of buttons, over the large title, as on an iPhone.
                edgeOffset: MediaQuery.paddingOf(context).top + GlassBarPlace.top.height,
                child: ListView(
                  controller: scroll,
                  padding: room,
                  children: [
                    if (!wide) Padding(padding: _sides(context).copyWith(bottom: 14), child: _searchField()),
                    if (shown.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 40),
                        child: f.narrows
                            ? GlassEmptyState(
                                icon: const Icon(CupertinoIcons.search),
                                title: Text(w.noMatches),
                                description: Text(w.searchHelp),
                                actions: [GlassEmptyStateAction(label: w.reset, onPressed: clearFilters)],
                              )
                            : GlassEmptyState(icon: const Icon(CupertinoIcons.checkmark_circle), title: Text(w.noTasks), description: Text(w.allClear)),
                      )
                    else ...[
                      GlassListSection(footer: Text(w.totalTasks(shown.length)), children: [for (final task in shown) _taskRow(task)]),
                    ],
                  ],
                ),
              );
            }),
    );
  }

  Widget _taskRow(Task t) {
    final muted = _Ink.secondary.at(context);
    final title = w.text(t.title), picked = c.selected.contains(t.id), large = largeText(context);
    // The project and the day it is due, on one line, as the Cupertino edition's rows.
    final detail = '${c.projectName(t.project)}${w.dot}${w.shortDate(t.due)}';
    final name = Text(title, style: t.done ? TextStyle(color: muted) : null);
    final urgent = t.priority == Priority.high
        ? Icon(CupertinoIcons.exclamationmark, size: 18, applyTextScaling: true, color: _Ink.orange.at(context), semanticLabel: w.priorityName(t.priority))
        : null;
    final row = GlassListRow(
      key: ValueKey('task-${t.id}'),
      leading: c.selecting
          // The row says it is picked; the circle only shows it.
          ? ExcludeSemantics(
              child: GlassCheckCircle(value: picked, onChanged: (_) => c.toggleSelection(t.id)),
            )
          : GlassCheckCircle(
              value: t.done,
              style: GlassCheckCircleStyle.completion,
              semanticLabel: w.done,
              onChanged: (done) => c.changeTasks([t.id], done: done),
            ),
      // Large text puts what a row says at its end on a line of its own: a sign alone stays with the name.
      title: large && urgent != null
          ? Row(
              spacing: 6,
              children: [
                Flexible(child: name),
                urgent,
              ],
            )
          : name,
      subtitle: Text(detail),
      additionalInfo: large ? null : urgent,
      accessory: c.selecting ? GlassRowAccessory.none : GlassRowAccessory.chevron,
      onTap: c.selecting ? () => c.toggleSelection(t.id) : () => open(t),
    );
    // The same row in Select mode, without its swipes: the section sees the rows stay, so they don't go out and come back in.
    return GlassSwipeRow(
      key: ValueKey('swipe-${t.id}'),
      startActions: [
        if (!c.selecting)
          GlassSwipeAction(
            label: t.done ? w.reopen : w.complete,
            icon: Icon(t.done ? CupertinoIcons.arrow_uturn_left : CupertinoIcons.checkmark),
            color: t.done ? _Ink.grey.at(context) : _Ink.green.at(context),
            onPressed: () => c.changeTasks([t.id], done: !t.done),
          ),
      ],
      endActions: [
        if (!c.selecting) GlassSwipeAction(label: w.delete, icon: const Icon(CupertinoIcons.trash), destructive: true, onPressed: () => deleteTasks([t.id])),
      ],
      child: Semantics(selected: c.selecting ? picked : null, child: _led(t.id, row)),
    );
  }

  void deleteTasks(Iterable<String> ids) {
    final removed = c.deleteTasks(ids);
    if (removed.isEmpty) return;
    GlassToaster.show(context, RawToast(message: w.deleted, actionLabel: w.undo, onAction: () => c.undoDelete(removed)));
  }

  /// Select mode's bar, in the tab bar's place as Mail's: Complete, and the rest in a menu.
  Widget selectBar() {
    final ids = c.selected, any = ids.isNotEmpty;
    // Complete in words where they fit beside the menu's key (28 from each side, 44 for the key, 12 between, 16 inside the glass each
    // side); a long word at a large text size takes the check's glyph instead.
    final room = MediaQuery.sizeOf(context).width - 56 - 44 - 12 - 32;
    final words = textWidth(context, w.complete, const TextStyle(fontSize: 17)) <= room;
    return GlassToolbar(
      semanticLabel: w.actions,
      children: [
        GlassButtonGroup(
          items: [
            GlassBarItem(
              label: words ? Text(w.complete) : null,
              icon: words ? null : const Icon(CupertinoIcons.checkmark_circle),
              semanticLabel: words ? null : w.complete,
              onPressed: any ? () => c.changeTasks(ids, done: true) : null,
            ),
          ],
        ),
        const GlassBarSpacer(),
        GlassMenu(
          semanticLabel: w.more,
          items: [
            GlassMenuItem(label: w.selectAll, icon: const Icon(CupertinoIcons.checkmark_circle), onSelected: c.selectResults),
            if (any) ...[
              GlassMenuItem(label: w.reopen, icon: const Icon(CupertinoIcons.arrow_uturn_left), onSelected: () => c.changeTasks(ids, done: false)),
              GlassMenuItem(
                label: w.move,
                icon: const Icon(CupertinoIcons.folder),
                onSelected: () async {
                  final project = await choose<String>(w.move, {for (final p in projects) p.id: w.text(p.name)});
                  if (mounted && project != null) c.changeTasks(ids, project: project);
                },
              ),
              GlassMenuItem(label: w.delete, icon: const Icon(CupertinoIcons.trash), destructive: true, onSelected: () => deleteTasks(ids)),
            ],
          ],
          child: const Padding(padding: EdgeInsets.all(12), child: Icon(CupertinoIcons.ellipsis)),
        ),
      ],
    );
  }

  // A wide window's table: the tasks' columns, a title sorts them, done tasks fifty to a page with the pager at the foot, and a row opens
  // its task.
  Widget _taskTable(ScrollController scroll, EdgeInsets room) => ListenableBuilder(
    listenable: c.table,
    builder: (context, _) {
      final t = c.table, sorted = t.column;
      return Padding(
        padding: EdgeInsets.only(left: room.left, top: room.top, right: room.right),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: GlassTable(
                controller: scroll,
                background: false,
                columns: [for (final id in taskColumnIds) GlassTableColumn(label: Text(taskHeading(w, id)), onSort: (_, _) => t.press(id))],
                sortColumnIndex: sorted == null ? null : taskColumnIds.indexOf(sorted),
                sortAscending: t.up,
                rows: [
                  for (final task in t.pageRows)
                    GlassTableRow(
                      key: ValueKey(task.id),
                      cells: [for (final id in taskColumnIds) id == taskColumnIds.first ? _led(task.id, Text(t.textOf(task, id))) : Text(t.textOf(task, id))],
                      selected: c.selecting && c.selected.contains(task.id),
                      onSelectChanged: (_) => c.selecting ? c.toggleSelection(task.id) : open(task),
                    ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: 8, bottom: room.bottom),
              child: t.pageCount > 1
                  ? Center(
                      child: GlassPagination(index: t.page, count: t.pageCount, onChanged: t.goToPage),
                    )
                  : null,
            ),
          ],
        ),
      );
    },
  );

  Widget _searchField() => GlassSearchField(controller: search, focusNode: searchFocus, hintText: w.titleOrId, onChanged: (v) => c.filter((f) => f.search = v));

  // On a wide window Filters stand in a popover over the bar's keys and change the list as they go: 375 wide, its top at the keys' top and
  // its middle over theirs, with no tail, as iPadOS's toolbar popover (848 to 1222 over keys from 956 to 1114, from y 10).
  Widget _filtersPopover(Widget keys) => GlassPopover(
    open: filtersShown,
    onOpenChanged: (open) {
      if (!open) redraw(() => filtersShown = false);
    },
    semanticLabel: w.filters,
    place: (keys, glass, room) {
      final rtl = Directionality.of(context) == TextDirection.rtl;
      final left = math.min(math.max(keys.center.dx - glass.width / 2, room.left), room.right - glass.width);
      // It grows out of Filters, the first key.
      return (topLeft: Offset(left, math.max(keys.top, room.top)), growsFrom: Offset(rtl ? keys.right - keys.height / 2 : keys.left + keys.height / 2, keys.center.dy));
    },
    content: (context) => ListenableBuilder(
      listenable: c,
      builder: (context, _) => SizedBox(
        width: 375,
        height: math.min(560.0, MediaQuery.sizeOf(context).height - 140),
        child: _Scroll(padding: const EdgeInsets.symmetric(vertical: 16), children: _filterSections(c.filters, (apply) => c.filter((_) => apply()), live: true)),
      ),
    ),
    child: keys,
  );

  void openFilters() => redraw(() {
    sheet = c.filters.copy();
    filtersOpen = true;
  });

  void _closeFilters({bool apply = false}) {
    if (apply) c.filter((f) => f.take(sheet));
    redraw(() => filtersOpen = false);
  }

  /// The phone's Filters: a sheet that changes its own copy of the filters until Apply.
  Widget filtersSheet(Widget child) => GlassSheet(
    open: filtersOpen,
    onOpenChanged: (open) {
      if (!open) _closeFilters();
    },
    // SwiftUI's [.medium, .large]: medium about half the screen, its top at 395 of 844 on an iPhone 16e; large the whole room, opaque,
    // over the page's bar. A Form: the grouped page colour there.
    heights: const [.532, 1],
    grouped: true,
    semanticLabel: w.filters,
    content: (context) => StatefulBuilder(
      builder: (context, setSheet) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // As iOS's sheets: close at the start, the tinted check that applies at the end.
            _sheetBar(
              w.filters,
              leading: barButton(w.cancel, CupertinoIcons.xmark, _closeFilters),
              trailing: GlassButtonGroup(
                tint: _Ink.accent(context),
                items: [GlassBarItem(icon: const Icon(CupertinoIcons.checkmark), semanticLabel: w.apply, onPressed: () => _closeFilters(apply: true))],
              ),
            ),
            Expanded(
              child: _Scroll(padding: const EdgeInsets.only(top: 6, bottom: 30), children: _filterSections(sheet, setSheet)),
            ),
          ],
        );
      },
    ),
    child: child,
  );

  /// What Filters offer, on [s]: the sheet's copy, or the filters themselves where they change the list as they go ([live]).
  List<Widget> _filterSections(TaskFilters s, void Function(VoidCallback) change, {bool live = false}) {
    Widget check(String label, bool on, VoidCallback toggle) => Semantics(
      checked: on,
      child: GlassListRow(title: Text(label), accessory: on ? GlassRowAccessory.checkmark : GlassRowAccessory.none, onTap: () => change(toggle)),
    );
    Set<T> flip<T>(Set<T> set, T value) => set.contains(value) ? ({...set}..remove(value)) : {...set, value};
    return [
      Padding(
        padding: _sides(context).copyWith(bottom: 22),
        child: Center(
          child: GlassSegmentedControl<TaskStatus>(
            value: s.status,
            semanticLabel: w.status,
            onChanged: (v) => change(() => s.status = v),
            children: {for (final v in TaskStatus.values) v: Text(w.statusName(v))},
          ),
        ),
      ),
      GlassListSection(
        children: [
          _Field(
            w.sort,
            GlassMenuPicker<TaskSort>(value: s.sort, options: TaskSort.values, labelOf: w.sortName, semanticLabel: w.sort, onChanged: (v) => change(() => s.sort = v)),
          ),
        ],
      ),
      GlassListSection(header: Text(w.project), children: [for (final p in projects) check(w.text(p.name), s.projects.contains(p.id), () => s.projects = flip(s.projects, p.id))]),
      GlassListSection(header: Text(w.assignee), children: [for (final p in team) check(w.text(p.name), s.assignees.contains(p.id), () => s.assignees = flip(s.assignees, p.id))]),
      GlassListSection(header: Text(w.labels), children: [for (final l in Label.values) check(w.labelName(l), s.labels.contains(l), () => s.labels = flip(s.labels, l))]),
      GlassListSection(
        children: [
          GlassListRow(
            title: Text(w.reset),
            role: GlassRowRole.action,
            onTap: () {
              // The search is the list's too.
              if (live) search.clear();
              change(() => s.clear());
            },
          ),
        ],
      ),
    ];
  }
}
