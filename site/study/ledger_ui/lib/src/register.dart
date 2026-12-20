part of '../stint_ledger.dart';

extension _Register on _BookState {
  Widget register() => NavigatorPopHandler<void>(
    onPopWithResult: (_) => navigator.currentState?.maybePop(),
    // The routes keep nodes of their own, as the app's navigator's do. Under
    // a container that merges, a route's node comes only when a list opens
    // over it, and on the web the field's input moves into it and loses the
    // focus the tap just gave it.
    child: Semantics(
      explicitChildNodes: true,
      child: Navigator(
        key: navigator,
        onGenerateRoute: (_) => PageRouteBuilder<void>(
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (ctx, _, _) => ListenableBuilder(
            listenable: c,
            builder: (ctx, _) => LayoutBuilder(
              builder: (_, panes) {
                // A table takes the whole width, and a task opens over it.
                final wide = PaneNotices.sideBySideAt(panes.maxWidth);
                final table = wide && c.taskLayout == TaskLayout.table;
                return RawListDetail<String>(
                  selectedItem: c.draft?.task.id,
                  onSelectedItemChanged: (id) {
                    if (id == null) c.openTask(null);
                  },
                  listWidth: 470,
                  sideBySide: wide && !table,
                  listBuilder: (_) => StintPane.list(
                    child: taskRegister(wide: wide, table: table),
                  ),
                  detailRouteBuilder: (build) =>
                      LedgerPageRoute<void>(builder: build),
                  detailBuilder: (_, id) => StintPane.detail(
                    child: _Record(key: ValueKey(id), book: this, id: id),
                  ),
                  emptyDetailBuilder: (_) => LedgerScreen(
                    body: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 22,
                      children: [
                        // The ask stands only beside a row to open; the projects
                        // stay, as a way back from a search that matched none.
                        if (c.hasRowToOpen) ...[
                          Text(w.chooseTask, style: ink.title),
                          Text(w.chooseTaskHelp, style: ink.body),
                        ],
                        if (c.state == DataState.ready &&
                            c.data.tasks.isNotEmpty) ...[
                          LedgerHead(Text(w.byProject)),
                          LedgerRows(
                            children: [
                              for (final p in projects)
                                LedgerRow(
                                  title: Text(w.text(p.name)),
                                  value: Text(
                                    w.number(
                                      c.openTasks
                                          .where((t) => t.project == p.id)
                                          .length,
                                    ),
                                    style: ink.amount,
                                  ),
                                  subtitle: Text(w.openTasks),
                                  onTap: () => c.filter((f) {
                                    f.projects = {p.id};
                                    f.status = TaskStatus.open;
                                  }),
                                ),
                            ],
                          ),
                        ],
                      ],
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
  Widget taskRegister({required bool wide, required bool table}) {
    final f = c.filters, result = c.visible;
    final top = bar(w.tasks, refresh: true, add: create);
    // Beside the side bar the masthead stands where every other page's
    // does (the wide screen's 56 from the start, 40 from the top), so the
    // header holds still between pages; the list keeps 20 to the pane.
    final room = LedgerLayout.isWide(context)
        ? const EdgeInsetsDirectional.fromSTEB(56, 40, 20, 12)
        : const EdgeInsetsDirectional.symmetric(horizontal: 20, vertical: 12);
    final controls = <Widget>[
      // The field holds one control however much is typed. ui_core's
      // field makes one node of a lone entry and splits it once a second
      // control joins; on the web that split set up a new input on the
      // first key, and the keys typed were lost. So the clear key is not
      // in the field: it stands over the field's end, in the glyph's slot,
      // a node of its own after the field's.
      Stack(
        children: [
          LedgerTextField(
            key: const ValueKey('search-tasks'),
            controller: search,
            labelText: w.search,
            textInputAction: TextInputAction.search,
            trailing: CompositedTransformTarget(
              link: searchEnd,
              child: ExcludeSemantics(
                child: f.search.isEmpty
                    ? Icon(
                        LucideIcons.search,
                        color: ink.textSecondary,
                        size: 18,
                      )
                    : SizedBox.square(
                        dimension: LedgerIconButton.sideOf(
                          ink,
                          LedgerIconButtonSize.medium,
                        ),
                      ),
              ),
            ),
            onChanged: (v) => c.filter((f) => f.search = v),
          ),
          if (f.search.isNotEmpty)
            PositionedDirectional(
              top: 0,
              start: 0,
              child: CompositedTransformFollower(
                link: searchEnd,
                targetAnchor: Alignment.center,
                followerAnchor: Alignment.center,
                child: action(LucideIcons.x, w.clear, () {
                  search.clear();
                  c.filter((f) => f.search = '');
                }),
              ),
            ),
        ],
      ),
      Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          filtersKey(wide),
          LedgerButton(
            Text(c.selecting ? w.stopSelecting : w.select),
            size: LedgerButtonSize.medium,
            onPressed: () => c.toggleSelection(),
          ),
        ],
      ),
      if (wide)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Semantics(
            container: true,
            label: w.view,
            child: LedgerSegmentedControl<TaskLayout>(
              options: TaskLayout.values,
              labelOf: w.layoutName,
              value: c.taskLayout,
              onChanged: show,
            ),
          ),
        ),
      if (f.count > 0)
        RawChipGroup(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (f.status != TaskStatus.all)
              LedgerChip(
                Text(w.statusName(f.status)),
                selected: true,
                onTap: () => c.filter((p) => p.status = TaskStatus.all),
              ),
            for (final id in f.projects)
              LedgerChip(
                Text(c.projectName(id)),
                selected: true,
                onTap: () =>
                    c.filter((f) => f.projects = {...f.projects}..remove(id)),
              ),
            for (final id in f.assignees)
              LedgerChip(
                Text(c.personName(id)),
                selected: true,
                onTap: () =>
                    c.filter((f) => f.assignees = {...f.assignees}..remove(id)),
              ),
            for (final label in f.labels)
              LedgerChip(
                Text(w.labelName(label)),
                selected: true,
                onTap: () =>
                    c.filter((f) => f.labels = {...f.labels}..remove(label)),
              ),
          ],
        ),
      if (c.selecting)
        Wrap(
          spacing: 16,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(w.selected(c.selected.length), style: ink.meta),
            LedgerToolbar(
              semanticLabel: w.actions,
              children: [
                action(LucideIcons.listChecks, w.selectAll, c.selectResults),
                for (final act in acts(c.selected))
                  action(
                    act.icon,
                    act.label,
                    c.selected.isEmpty ? null : act.run,
                  ),
              ],
            ),
          ],
        ),
    ];
    final matches = f.active && c.data.tasks.isNotEmpty;
    final empty = LedgerEmptyState(
      title: Text(matches ? w.noMatches : w.noTasks),
      body: Text(matches ? w.searchHelp : w.allClear),
      actionLabel: stintText(matches ? w.reset : null),
      onActionPressed: matches ? reset : null,
    );
    if (c.state != DataState.ready) {
      return LedgerPullToRefresh(
        onRefresh: c.refresh,
        child: LedgerScreen(
          topBar: top,
          padding: room,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [...controls, load(() => empty)],
          ),
        ),
      );
    }
    // The rows build as they scroll into view. The page keeps the screen's
    // own layout: on a phone the strip stands over the page and the
    // masthead scrolls with it, 28 above the first section; beside a rail
    // or side bar the masthead heads the page. The register ends the
    // shell's reserve under its last row.
    final desk = LedgerLayout.isWide(context);
    return LedgerPullToRefresh(
      onRefresh: c.refresh,
      child: LedgerScreen(
        topBar: LedgerTopBar.none,
        padding: EdgeInsets.zero,
        scrollable: false,
        body: Builder(
          builder: (inner) {
            final strip = !desk && !LedgerSideInset.besideOf(inner);
            return Stack(
              children: [
                Positioned.fill(
                  child: CustomScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    slivers: [
                      SliverPadding(
                        padding: room.copyWith(
                          top:
                              room.top +
                              (strip ? LedgerChromeMetrics.topBarHeight : 0),
                          bottom:
                              room.bottom + MediaQuery.paddingOf(inner).bottom,
                        ),
                        sliver: SliverMainAxisGroup(
                          slivers: [
                            SliverToBoxAdapter(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  LedgerBarSlotScope(
                                    slot: LedgerBarSlot.masthead,
                                    child: top,
                                  ),
                                  if (!desk)
                                    const SizedBox(
                                      height:
                                          LedgerChromeMetrics.firstSectionGap,
                                    ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    spacing: 14,
                                    children: [
                                      ...controls,
                                      // An empty list stands in the same page
                                      // as a full one, so the search field the
                                      // reader is typing in stays put (rebuilt
                                      // elsewhere, it lost the keys).
                                      if (result.isEmpty)
                                        empty
                                      else
                                        LedgerHead(
                                          Text(w.totalTasks(result.length)),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            if (table && result.isNotEmpty)
                              SliverToBoxAdapter(child: taskTable())
                            else
                              SliverList.separated(
                                itemCount: result.length,
                                itemBuilder: (_, i) => KeyedSubtree(
                                  key: ValueKey('task-row-${result[i].id}'),
                                  child: taskRow(result[i]),
                                ),
                                separatorBuilder: (_, _) => ColoredBox(
                                  color: ink.hairline,
                                  child: const SizedBox(
                                    height: LedgerLayout.hairline,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (strip)
                  Positioned(
                    left: 0,
                    top: 0,
                    right: 0,
                    child: LedgerBarSlotScope(
                      slot: LedgerBarSlot.strip,
                      child: top,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget taskRow(Task task) {
    final title = w.text(task.title);
    final selected = c.selecting
        ? c.selected.contains(task.id)
        : c.draft?.task.id == task.id;
    final row = ColoredBox(
      // A chosen row's paper is the band behind it.
      color: selected ? const Color(0x00000000) : ink.background,
      child: Row(
        children: [
          Expanded(
            child: LedgerRow(
              title: Text(title),
              subtitle: Text(
                '${c.projectName(task.project)}${w.dot}${w.shortDate(task.due)}',
              ),
              semanticLabel:
                  '$title, ${c.projectName(task.project)}, ${w.shortDate(task.due)}',
              onTap: () =>
                  c.selecting ? c.toggleSelection(task.id) : open(task),
            ),
          ),
          if (c.selecting)
            LedgerCheckbox(
              value: selected,
              semanticLabel: title,
              onChanged: (_) => c.toggleSelection(task.id),
            )
          else
            rowActions(task),
        ],
      ),
    );
    if (!selected) return row;
    // The chosen row as Ledger marks the current place: its paper in a
    // ring (the current nav link's), standing 12 out past the words at
    // either end so they sit inside it, on the list's gutter.
    final round = Radius.circular(
      ink.shapeScheme.corners.radius(RawCorner.medium),
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        PositionedDirectional(
          start: -12,
          end: -12,
          top: 0,
          bottom: 0,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: ink.selectedFill,
              borderRadius: BorderRadius.all(round),
              border: Border.all(color: ink.selectedRing),
            ),
          ),
        ),
        row,
      ],
    );
  }

  /// What can be done with the tasks [ids]: a row's sheet and the toolbar over
  /// the picked rows offer the same.
  List<({IconData icon, String label, VoidCallback run})> acts(
    Set<String> ids,
  ) {
    final done =
        ids.isNotEmpty &&
        c.data.tasks.where((t) => ids.contains(t.id)).every((t) => t.done);
    return [
      (
        icon: LucideIcons.check,
        label: done ? w.reopen : w.complete,
        run: () => change(ids, () => c.changeTasks(ids, done: !done)),
      ),
      (icon: LucideIcons.folderInput, label: w.move, run: () => move(ids)),
      (
        icon: LucideIcons.trash2,
        label: w.delete,
        run: () => change(ids, () => delete(ids)),
      ),
    ];
  }

  /// Runs [make] on the tasks [ids], once an open draft among them may go.
  Future<void> change(Set<String> ids, VoidCallback make) async {
    if (ids.contains(c.draft?.task.id) && !await mayLeave()) return;
    if (mounted) make();
  }

  Future<void> move(Set<String> ids) async {
    final to = await LedgerActionSheet.show<String>(
      context,
      title: w.move,
      cancelLabel: w.cancel,
      actions: [
        for (final p in projects)
          LedgerSheetAction(w.text(p.name), value: p.id),
      ],
    );
    if (mounted && to != null) {
      await change(ids, () => c.changeTasks(ids, project: to));
    }
  }

  void delete(Set<String> ids) {
    final deleted = c.deleteTasks(ids);
    LedgerToast.show(
      context,
      w.deleted,
      actionLabel: w.undo,
      onActionPressed: () => c.undoDelete(deleted),
    );
  }

  Widget rowActions(Task task) {
    final label = '${w.actions}${w.dot}${task.id}';
    return action(LucideIcons.ellipsis, label, () async {
      final run = await LedgerActionSheet.show<VoidCallback>(
        context,
        title: label,
        cancelLabel: w.cancel,
        actions: [
          for (final act in acts({task.id}))
            LedgerSheetAction(
              act.label,
              value: act.run,
              icon: Icon(act.icon),
              isDestructiveAction: act.label == w.delete,
            ),
        ],
      );
      if (mounted) run?.call();
    });
  }

  void reset() {
    search.clear();
    c.filter((f) => f.reset());
  }

  /// The tasks as a table: a press on a heading sorts, a row opens its task
  /// (or, while selecting, picks it), and done tasks come a page at a time
  /// under it.
  Widget taskTable() => ListenableBuilder(
    listenable: c.table,
    builder: (_, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        LedgerDataTable<Task>(
          controller: c.table,
          selectable: c.selecting,
          onActivate: open,
          cellText: c.table.text,
        ),
        if (c.table.pageCount > 1)
          Semantics(
            container: true,
            label: w.pages,
            child: Center(
              child: LedgerPagination(
                page: c.table.page + 1,
                pageCount: c.table.pageCount,
                onChanged: (p) => c.table.goToPage(p - 1),
              ),
            ),
          ),
      ],
    ),
  );

  /// Filters opens under its key on a wide window, beside the list it
  /// changes, and changes it as it goes; elsewhere a sheet, changed on Apply.
  Widget filtersKey(bool wide) {
    final f = c.filters;
    Widget key(VoidCallback onPressed) => LedgerButton(
      Text(f.count == 0 ? w.filters : '${w.filters} (${w.number(f.count)})'),
      icon: Icon(LucideIcons.listFilter),
      size: LedgerButtonSize.medium,
      onPressed: onPressed,
    );
    if (!wide) return key(filter);
    return LedgerPopover(
      semanticLabel: w.filters,
      width: 520,
      anchor: (_, anchor) => key(anchor.toggle),
      child: Builder(
        builder: (ctx) => ConstrainedBox(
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
                spacing: 14,
                children: [
                  filterFields(c.filters, c.filter, live: true),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: LedgerButton(Text(w.reset), onPressed: reset),
                  ),
                ],
              ),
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
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      StintColumns(
        minWidth: 180,
        spacing: 16,
        children: [
          LedgerSelect(
            labelText: w.status,
            value: f.status,
            items: [
              for (final s in TaskStatus.values)
                LedgerSelectItem(value: s, label: w.statusName(s)),
            ],
            onChanged: (v) => change((f) => f.status = v),
          ),
          LedgerSelect(
            labelText: w.sort,
            value: f.sort,
            items: [
              for (final s in TaskSort.values)
                LedgerSelectItem(value: s, label: w.sortName(s)),
            ],
            onChanged: (v) => change((f) => f.sort = v),
          ),
        ],
      ),
      // People and labels keep a field's width for their tags: beside the
      // projects only where both fit.
      StintColumns(
        minWidth: 200,
        spacing: 16,
        children: [
          LedgerCheckboxGroup<String>(
            labelText: w.project,
            options: [for (final p in projects) p.id],
            labelOf: c.projectName,
            value: f.projects,
            onChanged: (v) => change((f) => f.projects = v),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              live
                  ? LedgerCheckboxGroup<String>(
                      labelText: w.assignee,
                      options: [for (final p in team) p.id],
                      labelOf: c.personName,
                      value: f.assignees,
                      onChanged: (v) => change((f) => f.assignees = v),
                    )
                  : LedgerMultiSelect<String>(
                      labelText: w.assignee,
                      hintText: w.anyone,
                      options: [for (final p in team) p.id],
                      displayStringForOption: c.personName,
                      values: [
                        for (final p in team)
                          if (f.assignees.contains(p.id)) p.id,
                      ],
                      onChanged: (v) => change((f) => f.assignees = v.toSet()),
                    ),
              live
                  ? LedgerCheckboxGroup<Label>(
                      labelText: w.labels,
                      options: Label.values,
                      labelOf: w.labelName,
                      value: f.labels,
                      onChanged: (v) => change((f) => f.labels = v),
                    )
                  : LedgerMultiSelect<Label>(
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

  Future<void> filter() async {
    final draft = c.filters.copy();
    await LedgerSheet.show<void>(
      context,
      title: w.filters,
      builder: (sheet) => [
        StatefulBuilder(
          builder: (ctx, set) =>
              filterFields(draft, (edit) => set(() => edit(draft))),
        ),
      ],
      foot: (sheet) => [
        LedgerButton(
          Text(w.reset),
          onPressed: () {
            reset();
            Navigator.pop(sheet);
          },
        ),
        LedgerButton.filled(
          Text(w.apply),
          onPressed: () {
            c.filter((f) => f.take(draft));
            Navigator.pop(sheet);
          },
        ),
      ],
    );
  }
}
