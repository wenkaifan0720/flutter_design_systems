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
            builder: (ctx, _) => RawListDetail<String>(
              selectedItem: c.draft?.task.id,
              onSelectedItemChanged: (id) {
                if (id == null) c.openTask(null);
              },
              listWidth: 470,
              listBuilder: (_) => taskRegister(),
              detailRouteBuilder: (build) =>
                  LedgerPageRoute<void>(builder: build),
              detailBuilder: (_, id) =>
                  _Record(key: ValueKey(id), book: this, id: id),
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
            ),
          ),
        ),
      ),
    ),
  );

  Widget taskRegister() {
    final f = c.filters, result = c.visible;
    final top = bar(w.tasks, refresh: true);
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
          LedgerButton(
            Text(
              f.count == 0 ? w.filters : '${w.filters} (${w.number(f.count)})',
            ),
            icon: Icon(LucideIcons.listFilter),
            size: LedgerButtonSize.medium,
            onPressed: filter,
          ),
          LedgerButton(
            Text(c.selecting ? w.stopSelecting : w.select),
            size: LedgerButtonSize.medium,
            onPressed: () => c.toggleSelection(),
          ),
        ],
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
    final wide = LedgerLayout.isWide(context);
    return LedgerPullToRefresh(
      onRefresh: c.refresh,
      child: LedgerScreen(
        topBar: LedgerTopBar.none,
        padding: EdgeInsets.zero,
        scrollable: false,
        body: Builder(
          builder: (inner) {
            final strip = !wide && !LedgerSideInset.besideOf(inner);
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
                                  if (!wide)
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
    return ColoredBox(
      color: selected ? ink.selectedFill : ink.background,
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

  Future<void> filter() async {
    final f = c.filters;
    var status = f.status,
        chosen = f.projects,
        people = f.assignees,
        sort = f.sort;
    await LedgerSheet.show<void>(
      context,
      title: w.filters,
      builder: (sheet) => [
        StatefulBuilder(
          builder: (ctx, set) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              StintColumns(
                minWidth: 180,
                spacing: 16,
                children: [
                  LedgerSelect(
                    labelText: w.status,
                    value: status,
                    items: [
                      for (final s in TaskStatus.values)
                        LedgerSelectItem(value: s, label: w.statusName(s)),
                    ],
                    onChanged: (v) => set(() => status = v),
                  ),
                  LedgerSelect(
                    labelText: w.sort,
                    value: sort,
                    items: [
                      for (final s in TaskSort.values)
                        LedgerSelectItem(value: s, label: w.sortName(s)),
                    ],
                    onChanged: (v) => set(() => sort = v),
                  ),
                ],
              ),
              StintColumns(
                minWidth: 150,
                spacing: 16,
                children: [
                  LedgerCheckboxGroup<String>(
                    labelText: w.project,
                    options: [for (final p in projects) p.id],
                    labelOf: c.projectName,
                    value: chosen,
                    onChanged: (v) => set(() => chosen = v),
                  ),
                  LedgerCheckboxGroup<String>(
                    labelText: w.assignee,
                    options: [for (final p in team) p.id],
                    labelOf: c.personName,
                    value: people,
                    onChanged: (v) => set(() => people = v),
                  ),
                ],
              ),
            ],
          ),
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
            c.filter((f) {
              f.status = status;
              f.projects = chosen;
              f.assignees = people;
              f.sort = sort;
            });
            Navigator.pop(sheet);
          },
        ),
      ],
    );
  }
}
