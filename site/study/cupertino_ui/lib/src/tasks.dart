part of '../stint_cupertino.dart';

extension _Tasks on _Desk {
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

  /// Clears every filter and the search.
  void resetFilters() {
    search.clear();
    c.filter((f) => f.reset());
  }

  /// [wide]: the list and the open task side by side, or the tasks as a
  /// table, a task opening over it.
  Widget tasks(bool wide) {
    final draft = c.draft;
    final table = wide && c.taskLayout == TaskLayout.table;
    final editor = draft == null
        ? Visibility(
            visible: c.hasRowToOpen,
            child: Center(child: Text(w.chooseTask)),
          )
        : _Editor(
            this,
            draft,
            // Beside the list the pane has no bar to name it.
            titled: wide && !table,
            key: ValueKey(draft.task.id),
          );
    if (!wide) return draft == null ? list() : editor;
    if (table) {
      return draft == null
          ? list(wide: true, table: true)
          : Align(
              alignment: AlignmentDirectional.topStart,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: editor,
              ),
            );
    }
    return Row(
      children: [
        // One width whether a task is open or not: it narrowed by 28 when
        // one opened, so the list jumped under the pointer.
        SizedBox(
          width: 342,
          child: FocusTraversalGroup(child: list(wide: true)),
        ),
        Expanded(child: FocusTraversalGroup(child: editor)),
      ],
    );
  }

  Widget list({bool wide = false, bool table = false}) {
    final tasks = c.visible;
    return CustomScrollView(
      primary: false,
      slivers: [
        CupertinoSliverRefreshControl(onRefresh: c.refresh),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 0),
            // The clear key stands over the field, a node of its own: the
            // field's own clear key, appearing inside the field's node on
            // the first key, split it in two, and the web set up a new
            // input that dropped the keys and the focus.
            child: Stack(
              alignment: AlignmentDirectional.centerEnd,
              children: [
                CupertinoSearchTextField(
                  controller: search,
                  placeholder: w.search,
                  suffixMode: OverlayVisibilityMode.never,
                  padding: const EdgeInsetsDirectional.fromSTEB(5.5, 8, 30, 8),
                  onChanged: (v) => c.filter((f) => f.search = v),
                ),
                if (search.text.isNotEmpty)
                  Semantics(
                    container: true,
                    label: w.clear,
                    child: CupertinoButton(
                      padding: const EdgeInsetsDirectional.only(end: 5),
                      minimumSize: const Size(30, 30),
                      onPressed: () {
                        search.clear();
                        c.filter((f) => f.search = '');
                      },
                      child: Icon(
                        CupertinoIcons.xmark_circle_fill,
                        size: 20,
                        color: _secondaryInk(context),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                filtersKey(wide),
                CupertinoButton(
                  child: Text(c.selecting ? w.stopSelecting : w.select),
                  onPressed: () => c.toggleSelection(),
                ),
                _IconButton(w.refresh, CupertinoIcons.refresh, c.refresh),
              ],
            ),
          ),
        ),
        if (wide)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 4),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Semantics(
                  container: true,
                  label: w.view,
                  child: CupertinoSlidingSegmentedControl<TaskLayout>(
                    groupValue: c.taskLayout,
                    children: {
                      for (final l in TaskLayout.values)
                        l: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(w.layoutName(l)),
                        ),
                    },
                    onValueChanged: (l) {
                      if (l != null) show(l);
                    },
                  ),
                ),
              ),
            ),
          ),
        if (c.selecting)
          SliverToBoxAdapter(
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(w.selected(c.selected.length)),
                CupertinoButton(
                  onPressed: c.selectResults,
                  child: Text(w.selectAll),
                ),
                if (c.selected.isNotEmpty) actions(c.selected),
              ],
            ),
          ),
        if (removed.isNotEmpty)
          SliverToBoxAdapter(
            child: _RowTile(
              title: Text(w.deleted),
              trailing: CupertinoButton(
                onPressed: () {
                  c.undoDelete(removed);
                  removed = [];
                },
                child: Text(w.undo),
              ),
            ),
          ),
        if (table && tasks.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
            sliver: SliverToBoxAdapter(child: taskTable()),
          )
        else
          SliverToBoxAdapter(
            child: CupertinoListSection.insetGrouped(
              hasLeading: false,
              margin: EdgeInsets.symmetric(
                horizontal: c.settings.compact ? 8 : 16,
                vertical: c.settings.compact ? 4 : 10,
              ),
              children: [
                if (tasks.isEmpty)
                  _RowTile(
                    title: Text(c.data.tasks.isEmpty ? w.noTasks : w.noMatches),
                    subtitle: Text(
                      c.data.tasks.isEmpty ? w.allClear : w.searchHelp,
                    ),
                    onTap: c.filters.active && c.data.tasks.isNotEmpty
                        ? resetFilters
                        : null,
                  ),
                for (final task in tasks)
                  _RowTile(
                    title: Text(w.text(task.title)),
                    subtitle: Text(
                      '${c.projectName(task.project)}${w.dot}${w.shortDate(task.due)}',
                    ),
                    additionalInfo: c.selecting
                        ? Icon(
                            c.selected.contains(task.id)
                                ? CupertinoIcons.check_mark_circled_solid
                                : CupertinoIcons.circle,
                          )
                        : null,
                    selected: !c.selecting && c.draft?.task.id == task.id,
                    rowAction: c.selecting ? null : actions({task.id}),
                    onTap: () =>
                        c.selecting ? c.toggleSelection(task.id) : open(task),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  /// The tasks as a table, as a wide window lists files: a heading sorts
  /// by its column, a row opens its task, the pages turn at its foot.
  Widget taskTable() => ListenableBuilder(
    listenable: c.table,
    builder: (context, _) {
      final t = c.table;
      final theme = CupertinoTheme.of(context);
      final secondary = _secondaryInk(context);
      Widget line(List<Widget> cells) => Row(
        spacing: 12,
        children: [
          for (final (i, column) in t.columns.indexed)
            Expanded(
              flex: column.id == 'title' ? 3 : 2,
              child: Align(
                alignment: column.numeric
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                child: cells[i],
              ),
            ),
        ],
      );
      Widget heading(String id, String label, {required bool sortable}) {
        final sorted = t.sortColumn == id;
        return CupertinoButton(
          padding: EdgeInsets.zero,
          minimumSize: const Size(0, 36),
          onPressed: sortable ? () => t.sort(id) : null,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.textStyle.copyWith(
                    fontSize: 13,
                    fontWeight: sorted ? FontWeight.w600 : FontWeight.w400,
                    color: sorted
                        ? CupertinoColors.label.resolveFrom(context)
                        : secondary,
                  ),
                ),
              ),
              if (sorted)
                Icon(
                  t.ascending
                      ? CupertinoIcons.chevron_up
                      : CupertinoIcons.chevron_down,
                  size: 12,
                  color: CupertinoColors.label.resolveFrom(context),
                ),
            ],
          ),
        );
      }

      final rows = t.pageRows;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: line([
              for (final column in t.columns)
                heading(column.id, column.label, sortable: column.sortable),
            ]),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: CupertinoColors.secondarySystemGroupedBackground
                  .resolveFrom(context),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                for (final (i, task) in rows.indexed) ...[
                  if (i > 0)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 16),
                      child: Container(
                        height: 0.5,
                        color: CupertinoColors.separator.resolveFrom(context),
                      ),
                    ),
                  _TableRow(
                    selected: c.selecting && c.selected.contains(task.id),
                    onTap: () =>
                        c.selecting ? c.toggleSelection(task.id) : open(task),
                    child: line([
                      for (final column in t.columns)
                        Text(
                          t.text(task, column),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ]),
                  ),
                ],
              ],
            ),
          ),
          if (t.pageCount > 1)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Semantics(
                container: true,
                label: w.pages,
                child: Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    for (var p = 0; p < t.pageCount; p++)
                      Semantics(
                        selected: p == t.page,
                        child: CupertinoButton(
                          minimumSize: const Size(44, 44),
                          padding: EdgeInsets.zero,
                          onPressed: () => t.goToPage(p),
                          child: Text(
                            w.number(p + 1),
                            style: p == t.page
                                ? theme.textTheme.textStyle.copyWith(
                                    fontWeight: FontWeight.w600,
                                  )
                                : null,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );

  /// Filters: on a wide window a popover under the key, beside the list it
  /// changes, changing it as it goes; elsewhere a sheet, changed on Apply.
  Widget filtersKey(bool wide) {
    if (!wide) {
      return CupertinoButton(onPressed: filters, child: Text(w.filters));
    }
    return RawMenuAnchor(
      controller: filtersMenu,
      // Inside, the keys reach Escape; out of it, a press closes it.
      onOpen: () => WidgetsBinding.instance.addPostFrameCallback(
        (_) => filtersFocus.requestFocus(),
      ),
      builder: (_, menu, _) => CupertinoButton(
        onPressed: () => menu.isOpen ? menu.close() : menu.open(),
        child: Text(w.filters),
      ),
      overlayBuilder: (ctx, info) {
        const width = 520.0, gap = 8.0;
        final rtl = Directionality.of(ctx) == TextDirection.rtl;
        final room = math.max(gap, info.overlaySize.width - width - gap);
        final start = rtl
            ? info.anchorRect.right - width
            : info.anchorRect.left;
        final top = info.anchorRect.bottom + 4;
        return Positioned(
          left: start.clamp(gap, room),
          top: top,
          width: width,
          child: TapRegion(
            groupId: info.tapRegionGroupId,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: math.max(200, info.overlaySize.height - top - 16),
              ),
              // Raised over the page: by night its colours are the lighter,
              // elevated ones.
              child: CupertinoUserInterfaceLevel(
                data: CupertinoUserInterfaceLevelData.elevated,
                child: Builder(
                  builder: (ctx) => Focus(
                    focusNode: filtersFocus,
                    // An iPad popover: the grouped page's ground, its rows on it.
                    child: DecoratedBox(
                      // A hairline edge over what it holds, as a popover over a
                      // page of the same ground keeps its own.
                      position: DecorationPosition.foreground,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(
                          color: CupertinoColors.separator.resolveFrom(ctx),
                          width: 0.5,
                        ),
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: CupertinoColors.systemGroupedBackground
                              .resolveFrom(ctx),
                          borderRadius: BorderRadius.circular(13),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x33000000),
                              blurRadius: 30,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(13),
                          child: DefaultTextStyle(
                            style: CupertinoTheme.of(ctx).textTheme.textStyle,
                            child: ListenableBuilder(
                              listenable: c,
                              builder: (_, _) => SingleChildScrollView(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    filterFields(c.filters, c.filter),
                                    Align(
                                      alignment:
                                          AlignmentDirectional.centerStart,
                                      child: CupertinoButton(
                                        onPressed: resetFilters,
                                        child: Text(w.reset),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// The popover's fields, changing [f] through [change] as they go: status
  /// and order as segments (a list of choices would be a sheet of its own,
  /// over the popover), the rest as rows of checks, two columns of them.
  Widget filterFields(
    TaskFilters f,
    void Function(void Function(TaskFilters) edit) change,
  ) {
    Widget segments<T extends Object>(
      String label,
      T value,
      Map<T, String> names,
      ValueChanged<T> apply,
    ) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Text(label, style: TextStyle(color: _secondaryInk(context))),
          CupertinoSlidingSegmentedControl<T>(
            groupValue: value,
            children: {
              for (final MapEntry(key: v, value: name) in names.entries)
                v: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(name, textAlign: TextAlign.center),
                ),
            },
            onValueChanged: (v) {
              if (v != null) apply(v);
            },
          ),
        ],
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        segments(w.status, f.status, {
          for (final s in TaskStatus.values) s: w.statusName(s),
        }, (v) => change((f) => f.status = v)),
        segments(w.sort, f.sort, {
          for (final s in TaskSort.values) s: w.sortName(s),
        }, (v) => change((f) => f.sort = v)),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: [
                  _Checks(w.project, f.projects, {
                    for (final p in projects) p.id: w.text(p.name),
                  }, (ids) => change((f) => f.projects = ids)),
                  _Checks(w.labels, f.labels, {
                    for (final l in Label.values) l: w.labelName(l),
                  }, (labels) => change((f) => f.labels = labels)),
                ],
              ),
            ),
            Expanded(
              child: _Checks(w.assignee, f.assignees, {
                for (final p in team) p.id: w.text(p.name),
              }, (ids) => change((f) => f.assignees = ids)),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> filters() async {
    final draft = c.filters.copy();
    Widget form(BuildContext ctx, ScrollController? scroll) => StatefulBuilder(
      builder: (ctx, change) => CupertinoPageScaffold(
        backgroundColor: CupertinoColors.systemGroupedBackground,
        navigationBar: CupertinoNavigationBar(
          middle: Text(w.filters),
          leading: CupertinoButton(
            padding: EdgeInsets.zero,
            child: Text(w.cancel),
            onPressed: () => Navigator.pop(ctx),
          ),
          trailing: CupertinoButton(
            padding: EdgeInsets.zero,
            child: Text(w.apply),
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ),
        child: SafeArea(
          child: ListView(
            controller: scroll,
            children: [
              CupertinoListSection.insetGrouped(
                hasLeading: false,
                children: [
                  _SettingRow(w.status, w.statusName(draft.status), () async {
                    final v = await choose(w.status, {
                      for (final s in TaskStatus.values) s: w.statusName(s),
                    }, value: draft.status);
                    if (ctx.mounted && v != null) {
                      change(() => draft.status = v);
                    }
                  }),
                  _SettingRow(w.sort, w.sortName(draft.sort), () async {
                    final v = await choose(w.sort, {
                      for (final s in TaskSort.values) s: w.sortName(s),
                    }, value: draft.sort);
                    if (ctx.mounted && v != null) change(() => draft.sort = v);
                  }),
                ],
              ),
              _Checks(w.project, draft.projects, {
                for (final p in projects) p.id: w.text(p.name),
              }, (ids) => change(() => draft.projects = ids)),
              _Checks(w.assignee, draft.assignees, {
                for (final p in team) p.id: w.text(p.name),
              }, (ids) => change(() => draft.assignees = ids)),
              _Checks(w.labels, draft.labels, {
                for (final l in Label.values) l: w.labelName(l),
              }, (labels) => change(() => draft.labels = labels)),
              CupertinoButton(
                child: Text(w.reset),
                onPressed: () => change(draft.reset),
              ),
            ],
          ),
        ),
      ),
    );
    final ok = await _present<bool>(context, height: 620, form);
    if (ok == true && mounted) c.filter((f) => f.take(draft));
  }

  Future<void> changeRows(Set<String> ids, VoidCallback act) async {
    if (ids.contains(c.draft?.task.id) && !await mayLeave()) return;
    if (mounted) act();
  }

  Widget actions(Set<String> ids) {
    final done = c.data.tasks
        .where((t) => ids.contains(t.id))
        .every((t) => t.done);
    return CupertinoMenuAnchor(
      builder: (ctx, ctrl, _) => _IconButton(
        '${w.actions}${w.dot}${ids.length == 1 ? ids.first : w.number(ids.length)}',
        CupertinoIcons.ellipsis_circle,
        ctrl.open,
      ),
      menuChildren: [
        // A pull-down's items carry their symbol at the trailing end;
        // Delete in the destructive red.
        CupertinoMenuItem(
          trailing: Icon(
            done
                ? CupertinoIcons.arrow_uturn_left
                : CupertinoIcons.checkmark_circle,
          ),
          child: Text(done ? w.reopen : w.complete),
          onPressed: () =>
              changeRows(ids, () => c.changeTasks(ids, done: !done)),
        ),
        CupertinoMenuItem(
          trailing: const Icon(CupertinoIcons.folder),
          child: Text(w.move),
          onPressed: () async {
            final v = await choose(w.project, {
              for (final p in projects) p.id: w.text(p.name),
            });
            if (mounted && v != null) {
              await changeRows(ids, () => c.changeTasks(ids, project: v));
            }
          },
        ),
        CupertinoMenuItem(
          isDestructiveAction: true,
          trailing: const Icon(CupertinoIcons.trash),
          child: Text(w.delete),
          onPressed: () => changeRows(ids, () {
            removed = c.deleteTasks(ids);
          }),
        ),
      ],
    );
  }
}

/// Choices of which several can hold at once: a row each, a check mark on the
/// chosen ones.
class _Checks<T> extends StatelessWidget {
  const _Checks(this.label, this.chosen, this.names, this.apply);
  final String label;
  final Set<T> chosen;
  final Map<T, String> names;
  final ValueChanged<Set<T>> apply;
  @override
  Widget build(BuildContext context) => CupertinoListSection.insetGrouped(
    hasLeading: false,
    header: Text(label),
    children: [
      for (final MapEntry(key: id, value: name) in names.entries)
        _RowTile(
          title: Text(name),
          checked: chosen.contains(id),
          trailing: chosen.contains(id)
              ? Icon(
                  CupertinoIcons.check_mark,
                  color: CupertinoTheme.of(context).primaryColor,
                )
              : null,
          onTap: () => apply(
            chosen.contains(id) ? ({...chosen}..remove(id)) : {...chosen, id},
          ),
        ),
    ],
  );
}

/// A row of the tasks' table: pressed, it opens its task (or, picking,
/// picks it); picked, it is tinted.
class _TableRow extends StatelessWidget {
  const _TableRow({
    required this.child,
    required this.onTap,
    this.selected = false,
  });
  final Widget child;
  final VoidCallback onTap;
  final bool selected;
  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ColoredBox(
          color: selected
              ? CupertinoColors.systemFill.resolveFrom(context)
              : const Color(0x00000000),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            child: child,
          ),
        ),
      ),
    ),
  );
}

class _Editor extends StatefulWidget {
  const _Editor(this.desk, this.draft, {this.titled = false, super.key});
  final _Desk desk;
  final TaskDraft draft;

  /// Whether it names a new task over its form, where no bar does.
  final bool titled;
  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  late final scroll = ScrollController(keepScrollOffset: false);
  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  _Desk get desk => widget.desk;
  TaskDraft get draft => widget.draft;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: draft,
    builder: (context, _) {
      final c = desk.c,
          w = c.words,
          t = draft.task,
          errors = draft.submitted ? draft.errors(w) : const <String, String>{};
      final commenting = !draft.isNew && c.taskView == TaskView.comments;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.titled && draft.isNew)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Semantics(
                header: true,
                child: Text(
                  w.newTask,
                  style: CupertinoTheme.of(context).textTheme.navTitleTextStyle,
                ),
              ),
            ),
          // A new task has nothing to say yet: its form alone.
          if (!draft.isNew)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: CupertinoSlidingSegmentedControl<TaskView>(
                groupValue: c.taskView,
                children: {
                  for (final view in TaskView.values)
                    view: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(switch (view) {
                        TaskView.details => w.details,
                        TaskView.comments => w.commentsTab(
                          c.thread(t.id).length,
                        ),
                      }, textAlign: TextAlign.center),
                    ),
                },
                onValueChanged: (view) {
                  if (view case final view?) c.showTask(view);
                },
              ),
            ),
          Expanded(
            child: commenting
                ? _comments(context)
                : ListView(
                    controller: scroll,
                    primary: false,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    children: [
                      CupertinoListSection.insetGrouped(
                        margin: const EdgeInsets.only(bottom: 16),
                        hasLeading: false,
                        header: Text(t.id),
                        children: [
                          _Input(
                            w.title,
                            w.text(t.title),
                            (v) => draft.title(v, w.language),
                            error: errors['title'],
                          ),
                          _Input(
                            w.notes,
                            w.text(t.notes),
                            (v) => draft.notes(v, w.language),
                            lines: 3,
                          ),
                          _SettingRow(
                            w.project,
                            c.projectName(t.project),
                            () async {
                              final v = await desk.choose(w.project, {
                                for (final p in projects) p.id: w.text(p.name),
                              }, value: t.project);
                              if (context.mounted && v != null) {
                                draft.edit(t.copyWith(project: v));
                              }
                            },
                          ),
                          _SettingRow(
                            w.assignee,
                            c.personName(t.assignee),
                            () async {
                              final v = await desk.choose(
                                w.assignee,
                                {for (final p in team) p.id: w.text(p.name)},
                                value: t.assignee,
                                searchable: true,
                              );
                              if (context.mounted && v != null) {
                                draft.edit(t.copyWith(assignee: v));
                              }
                            },
                          ),
                          _SettingRow(w.due, w.shortDate(t.due), () async {
                            final v = await _pick(context, w, t.due);
                            if (context.mounted && v != null) draft.setDue(v);
                          }),
                          _Input(
                            w.estimate,
                            w.number(t.estimate),
                            (v) => draft.edit(
                              t.copyWith(estimate: w.parseMinutes(v) ?? 0),
                            ),
                            numeric: true,
                            error: errors['estimate'],
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            child: SizedBox(
                              width: double.infinity,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 8,
                                children: [
                                  Text(w.priority),
                                  CupertinoSlidingSegmentedControl<Priority>(
                                    groupValue: t.priority,
                                    children: {
                                      for (final v in Priority.values)
                                        v: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 4,
                                          ),
                                          child: Text(w.priorityName(v)),
                                        ),
                                    },
                                    onValueChanged: (v) {
                                      if (v != null) {
                                        draft.edit(t.copyWith(priority: v));
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      CupertinoListSection.insetGrouped(
                        margin: const EdgeInsets.only(bottom: 16),
                        header: Text(w.labels),
                        hasLeading: false,
                        children: [
                          for (final l in Label.values)
                            _RowTile(
                              title: Text(w.labelName(l)),
                              checked: t.labels.contains(l),
                              trailing: t.labels.contains(l)
                                  ? Icon(
                                      CupertinoIcons.check_mark,
                                      color: CupertinoTheme.of(context)
                                          .primaryColor,
                                    )
                                  : null,
                              onTap: () => draft.toggle(l),
                            ),
                        ],
                      ),
                      CupertinoListSection.insetGrouped(
                        margin: const EdgeInsets.only(bottom: 16),
                        hasLeading: false,
                        children: [
                          _RowTile(
                            title: Text(w.done),
                            trailing: CupertinoSwitch(
                              value: t.done,
                              onChanged: (v) => draft.edit(t.copyWith(done: v)),
                            ),
                          ),
                          _RowTile(
                            title: Text(w.reminder),
                            trailing: CupertinoSwitch(
                              value: t.reminder,
                              onChanged: (v) =>
                                  draft.edit(t.copyWith(reminder: v)),
                            ),
                          ),
                          if (t.reminder)
                            _SettingRow(
                              w.reminderTime,
                              w.clock(t.reminderMinute),
                              () async {
                                final v = await _pick(
                                  context,
                                  w,
                                  DateTime(
                                    2026,
                                    11,
                                    20,
                                    t.reminderMinute ~/ 60,
                                    t.reminderMinute % 60,
                                  ),
                                  mode: CupertinoDatePickerMode.time,
                                );
                                if (context.mounted && v != null) {
                                  draft.edit(
                                    t.copyWith(
                                      reminderMinute: v.hour * 60 + v.minute,
                                    ),
                                  );
                                }
                              },
                            ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: draft.dirty
                            ? CupertinoButton.filled(
                                onPressed: desk.save,
                                child: Text(w.save),
                              )
                            : Semantics(
                                liveRegion: true,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    spacing: 6,
                                    children: [
                                      const Icon(CupertinoIcons.check_mark),
                                      Flexible(child: Text(w.saved)),
                                    ],
                                  ),
                                ),
                              ),
                      ),
                    ],
                  ),
          ),
          if (commenting) _writeComment(),
        ],
      );
    },
  );

  /// The thread as list rows, each with who wrote it and when.
  Widget _comments(BuildContext context) {
    final c = desk.c, w = c.words, id = draft.task.id;
    if (c.thread(id).isEmpty) return Center(child: Text(w.noComments));
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: TaskThread(
        model: c,
        task: id,
        gaps: (run: 8, turn: 8, day: 20),
        day: (context, name) => Padding(
          padding: const EdgeInsetsDirectional.only(start: 20),
          child: Text(name, style: TextStyle(color: _secondaryInk(context))),
        ),
        bubble: (_, item) {
          final (:comment, position: _, opensDay: _) = item;
          return CupertinoListSection.insetGrouped(
            margin: EdgeInsets.zero,
            topMargin: 0,
            hasLeading: false,
            children: [
              _RowTile(
                title: Text(w.text(comment.text)),
                subtitle: Text(
                  '${c.personName(comment.person)}${w.dot}${w.clock(minuteOfDay(comment.at))}',
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _writeComment() {
    final c = desk.c, w = c.words;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: CommentField(
        onSend: (text) => c.comment(draft.task.id, text),
        builder: (context, text, send) => CupertinoTextField(
          controller: text,
          placeholder: w.writeComment,
          minLines: 1,
          maxLines: 4,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: CupertinoColors.secondarySystemGroupedBackground.resolveFrom(
              context,
            ),
            border: Border.all(
              color: CupertinoColors.separator.resolveFrom(context),
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          // A CupertinoButton does not tell a screen reader it is disabled.
          suffix: MergeSemantics(
            child: Semantics(
              enabled: send != null,
              child: CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: send,
                child: Icon(
                  CupertinoIcons.arrow_up_circle_fill,
                  size: 30,
                  semanticLabel: w.send,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Input extends StatefulWidget {
  const _Input(
    this.label,
    this.initial,
    this.edit, {
    this.lines = 1,
    this.numeric = false,
    this.error,
  });
  final String label, initial;
  final String? error;
  final ValueChanged<String> edit;
  final int lines;
  final bool numeric;
  @override
  State<_Input> createState() => _InputState();
}

class _InputState extends State<_Input> {
  late final controller = TextEditingController(text: widget.initial);
  @override
  void didUpdateWidget(_Input oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initial != widget.initial &&
        controller.text != widget.initial) {
      controller.value = TextEditingValue(
        text: widget.initial,
        selection: TextSelection.collapsed(offset: widget.initial.length),
      );
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        // Named once: seen above the field, heard on the field.
        ExcludeSemantics(
          child: Text(
            widget.label,
            style: CupertinoTheme.of(context).textTheme.textStyle.copyWith(
              color: CupertinoColors.secondaryLabel.resolveFrom(context),
            ),
          ),
        ),
        // One node: the name with the field's own value and keys.
        MergeSemantics(
          child: Semantics(
            label: widget.label,
            child: CupertinoTextField.borderless(
              controller: controller,
              padding: EdgeInsets.zero,
              minLines: widget.lines,
              maxLines: widget.lines == 1 ? 1 : 8,
              keyboardType: widget.numeric ? TextInputType.number : null,
              inputFormatters: widget.numeric
                  ? [FilteringTextInputFormatter.allow(RegExp('[0-9٠-٩０-９]'))]
                  : null,
              onChanged: widget.edit,
            ),
          ),
        ),
        if (widget.error != null)
          Semantics(
            liveRegion: true,
            child: Text(
              widget.error!,
              style: const TextStyle(color: CupertinoColors.systemRed),
            ),
          ),
      ],
    ),
  );
}
