part of '../stint_material.dart';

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
  Widget workspaceTasks(bool wide) {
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
    if (!wide) return draft == null ? taskList() : editor;
    if (table) {
      return draft == null ? taskList(wide: true, table: true) : editor;
    }
    return Row(
      children: [
        SizedBox(
          width: 355,
          child: StintPane.list(child: taskList(wide: true)),
        ),
        const VerticalDivider(width: 1),
        Expanded(child: StintPane.detail(child: editor)),
      ],
    );
  }

  Widget taskList({bool wide = false, bool table = false}) {
    final tasks = c.visible;
    return RefreshIndicator(
      onRefresh: c.refresh,
      child: ListView(
        padding: const EdgeInsets.all(12),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SearchBar(
            controller: search,
            hintText: w.search,
            leading: const Icon(Icons.search),
            trailing: [
              if (search.text.isNotEmpty)
                IconButton(
                  tooltip: w.clear,
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    search.clear();
                    c.filter((f) => f.search = '');
                  },
                ),
            ],
            onChanged: (text) => c.filter((f) => f.search = text),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              filtersKey(wide),
              TextButton(
                onPressed: () => c.toggleSelection(),
                child: Text(c.selecting ? w.stopSelecting : w.select),
              ),
              IconButton(
                tooltip: w.refresh,
                onPressed: c.refresh,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          if (wide) ...[
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Semantics(
                container: true,
                label: w.view,
                child: SegmentedButton<TaskLayout>(
                  showSelectedIcon: false,
                  segments: [
                    for (final l in TaskLayout.values)
                      ButtonSegment(
                        value: l,
                        label: StintTitle(w.layoutName(l)),
                      ),
                  ],
                  selected: {c.taskLayout},
                  onSelectionChanged: (next) => show(next.first),
                ),
              ),
            ),
            // The rows keep clear of the switch, as the bar's keys keep
            // clear of each other: a chosen first row's fill met it.
            const SizedBox(height: 8),
          ],
          if (c.selecting)
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(w.selected(c.selected.length)),
                TextButton(
                  onPressed: c.selectResults,
                  child: Text(w.selectAll),
                ),
                if (c.selected.isNotEmpty) menu(c.selected),
              ],
            ),
          if (tasks.isEmpty)
            ListTile(
              title: Text(c.data.tasks.isEmpty ? w.noTasks : w.noMatches),
              subtitle: Text(c.data.tasks.isEmpty ? w.allClear : w.searchHelp),
              trailing: c.filters.active && c.data.tasks.isNotEmpty
                  ? TextButton(onPressed: resetFilters, child: Text(w.reset))
                  : null,
            ),
          if (table && tasks.isNotEmpty)
            taskTable()
          else
            for (final task in tasks)
              // M3's selected row: the secondary container behind it, not a
              // tint on its words alone.
              ListTile(
                selectedTileColor: Theme.of(context)
                    .colorScheme
                    .secondaryContainer,
                selectedColor: Theme.of(context)
                    .colorScheme
                    .onSecondaryContainer,
                selected: c.selecting
                    ? c.selected.contains(task.id)
                    : c.draft?.task.id == task.id,
                leading: c.selecting
                    ? Checkbox(
                        value: c.selected.contains(task.id),
                        onChanged: (_) => c.toggleSelection(task.id),
                      )
                    : null,
                title: Text(w.text(task.title)),
                subtitle: Text(
                  '${c.projectName(task.project)}${w.dot}${w.shortDate(task.due)}',
                ),
                trailing: c.selecting ? null : menu({task.id}),
                onTap: () =>
                    c.selecting ? c.toggleSelection(task.id) : open(task),
              ),
        ],
      ),
    );
  }

  /// The tasks as Material's paged table: a heading sorts, the pages turn
  /// at its foot, a row opens its task.
  Widget taskTable() {
    final t = c.table, columns = t.columns, sorted = t.sortColumn;
    return PaginatedDataTable(
      key: ValueKey((c.selecting, c.filters.status, c.filters.sort)),
      rowsPerPage: t.pageSize ?? math.max(1, t.filteredRows.length),
      showCheckboxColumn: c.selecting,
      sortColumnIndex: sorted == null
          ? null
          : columns.indexWhere((column) => column.id == sorted),
      sortAscending: t.ascending,
      columns: [
        for (final column in columns)
          DataColumn(
            label: Text(column.label),
            numeric: column.numeric,
            // A new heading sorts smallest first; the sorted one turns.
            onSort: column.sortable ? (_, _) => t.sort(column.id) : null,
          ),
      ],
      source: taskRows,
    );
  }

  /// Filters: on a wide window a menu's surface under the key, beside the
  /// list it changes, changing it as it goes; elsewhere a sheet or a dialog,
  /// changed on Apply.
  Widget filtersKey(bool wide) {
    Widget key(VoidCallback onPressed) => OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.tune),
      label: Text(w.filters),
    );
    if (!wide) return key(filters);
    // Escape or a press outside closes it; what is pressed inside keeps it
    // open.
    return MenuAnchor(
      builder: (_, menu, _) =>
          key(() => menu.isOpen ? menu.close() : menu.open()),
      menuChildren: [
        ListenableBuilder(
          listenable: c,
          builder: (_, _) => SizedBox(
            width: 520,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  filterFields(c.filters, c.filter, live: true),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      onPressed: resetFilters,
                      child: Text(w.reset),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// The fields of the filters [f]; [change] edits them, a sheet's copy or
  /// the list's own. [live], in the menu, status and order are radios: a
  /// dropdown's list is a route of its own, and would close the menu.
  Widget filterFields(
    TaskFilters f,
    void Function(void Function(TaskFilters) edit) change, {
    bool live = false,
  }) {
    Widget one<T>(
      String label,
      T value,
      Map<T, String> names,
      ValueChanged<T> apply,
    ) => live
        ? _Radios<T>(label, value, names, apply)
        : _Option<T>(label, value, names, apply);
    final pair = [
      one(w.status, f.status, {
        for (final v in TaskStatus.values) v: w.statusName(v),
      }, (v) => change((f) => f.status = v)),
      one(w.sort, f.sort, {
        for (final v in TaskSort.values) v: w.sortName(v),
      }, (v) => change((f) => f.sort = v)),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (live)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [for (final field in pair) Expanded(child: field)],
          )
        else
          ...pair,
        _Choices(w.project, f.projects, {
          for (final p in projects) p.id: w.text(p.name),
        }, (ids) => change((f) => f.projects = ids)),
        _Choices(w.assignee, f.assignees, {
          for (final p in team) p.id: w.text(p.name),
        }, (ids) => change((f) => f.assignees = ids)),
        _Choices(w.labels, f.labels, {
          for (final l in Label.values) l: w.labelName(l),
        }, (labels) => change((f) => f.labels = labels)),
      ],
    );
  }

  Future<void> filters() async {
    final draft = c.filters.copy();
    final applied = await _raise<bool>(
      context,
      (ctx) => StatefulBuilder(
        builder: (ctx, update) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                heading(w.filters),
                // The title stands clear of the first field (it sat 8 px
                // over Status's label, under the sheet's taller head).
                const SizedBox(height: 16),
                filterFields(draft, (edit) => update(() => edit(draft))),
                const SizedBox(height: 8),
                // Its keys as Add entry's: at the end, with a Cancel to
                // leave by (the dialog has no other).
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  children: [
                    TextButton(
                      onPressed: () => update(draft.reset),
                      child: Text(w.reset),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: Text(w.cancel),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: Text(w.apply),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (mounted && applied == true) c.filter((f) => f.take(draft));
  }

  Widget menu(Set<String> ids) {
    final done = c.data.tasks
        .where((t) => ids.contains(t.id))
        .every((t) => t.done);
    return MenuAnchor(
      builder: (ctx, ctrl, _) => IconButton(
        tooltip:
            '${w.actions}${w.dot}${ids.length == 1 ? ids.first : w.number(ids.length)}',
        onPressed: ctrl.open,
        icon: const Icon(Icons.more_vert),
      ),
      menuChildren: [
        MenuItemButton(
          onPressed: () => operate(ids, () => c.changeTasks(ids, done: !done)),
          child: Text(done ? w.reopen : w.complete),
        ),
        SubmenuButton(
          menuChildren: [
            for (final project in projects)
              MenuItemButton(
                onPressed: () =>
                    operate(ids, () => c.changeTasks(ids, project: project.id)),
                child: Text(w.text(project.name)),
              ),
          ],
          child: Text(w.move),
        ),
        MenuItemButton(
          onPressed: () => operate(ids, () {
            final deleted = c.deleteTasks(ids);
            _say(
              context,
              w.deleted,
              action: SnackBarAction(
                label: w.undo,
                onPressed: () => c.undoDelete(deleted),
              ),
            );
          }),
          child: Text(w.delete),
        ),
      ],
    );
  }

  Future<void> operate(Set<String> ids, VoidCallback change) async {
    if (ids.contains(c.draft?.task.id) && !await mayLeave()) return;
    if (mounted) change();
  }
}

/// Choices of which several can hold at once, as M3's filter chips.
class _Choices<T> extends StatelessWidget {
  const _Choices(this.label, this.chosen, this.names, this.apply);
  final String label;
  final Set<T> chosen;
  final Map<T, String> names;
  final ValueChanged<Set<T>> apply;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final MapEntry(key: id, value: name) in names.entries)
              FilterChip(
                label: Text(name),
                selected: chosen.contains(id),
                onSelected: (on) =>
                    apply(on ? {...chosen, id} : ({...chosen}..remove(id))),
              ),
          ],
        ),
      ],
    ),
  );
}

/// One of a few, as radios: where a dropdown's list, a route of its own,
/// would close the menu it opens from.
class _Radios<T> extends StatelessWidget {
  const _Radios(this.label, this.value, this.values, this.apply);
  final String label;
  final T value;
  final Map<T, String> values;
  final ValueChanged<T> apply;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        RadioGroup<T>(
          groupValue: value,
          onChanged: (v) {
            if (v != null) apply(v);
          },
          child: Column(
            children: [
              for (final item in values.entries)
                RadioListTile<T>(
                  value: item.key,
                  title: Text(item.value),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// The table's rows from the tasks' controller, a page at a time, told
/// again when the tasks, their order or what is picked change.
class _TaskRows extends DataTableSource {
  _TaskRows(this.desk) {
    desk.c.addListener(notifyListeners);
    desk.c.table.addListener(notifyListeners);
  }

  final _Desk desk;
  StintController get c => desk.c;

  @override
  DataRow? getRow(int index) {
    final rows = c.table.filteredRows;
    if (index >= rows.length) return null;
    final task = rows[index];
    return DataRow.byIndex(
      index: index,
      selected: c.selecting
          ? c.selected.contains(task.id)
          : c.draft?.task.id == task.id,
      onSelectChanged: (_) =>
          c.selecting ? c.toggleSelection(task.id) : desk.open(task),
      cells: [
        for (final column in c.table.columns)
          DataCell(Text(c.table.text(task, column))),
      ],
    );
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => c.table.filteredRows.length;

  @override
  int get selectedRowCount => c.selecting ? c.selected.length : 0;

  @override
  void dispose() {
    c.removeListener(notifyListeners);
    c.table.removeListener(notifyListeners);
    super.dispose();
  }
}

/// A task's details and its comments, on M3's tabs.
class _TaskTabs extends StatefulWidget {
  const _TaskTabs({required this.labels, required this.view, this.unread = 0});
  final List<String> labels;
  final StintController view;

  /// The comments not yet read, counted on the last tab.
  final int unread;
  @override
  State<_TaskTabs> createState() => _TaskTabsState();
}

class _TaskTabsState extends State<_TaskTabs>
    with SingleTickerProviderStateMixin {
  late final tabs = TabController(
    length: widget.labels.length,
    initialIndex: widget.view.taskView.index,
    vsync: this,
  );
  @override
  void dispose() {
    tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.view.words, unread = widget.unread;
    return TabBar(
      controller: tabs,
      onTap: (i) => widget.view.showTask(TaskView.values[i]),
      tabs: [
        for (final (i, label) in widget.labels.indexed)
          // Material's tabs carry a badge after their label: here, the
          // count of comments not yet read.
          if (i == TaskView.comments.index && unread > 0)
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  Flexible(child: StintTitle(label)),
                  Semantics(
                    label: w.unreadCount(unread),
                    excludeSemantics: true,
                    child: Badge(label: Text(w.number(unread))),
                  ),
                ],
              ),
            )
          else
            Tab(text: label),
      ],
    );
  }
}

/// A teammate's comment as a list row: who and when over what they said, the
/// face on the first of a run.
class _CommentRow extends StatelessWidget {
  const _CommentRow(this.c, this.item);
  final StintController c;
  final ThreadComment item;
  @override
  Widget build(BuildContext context) {
    final w = c.words, theme = Theme.of(context);
    final (:comment, :position, opensDay: _) = item;
    final opens = position == .single || position == .first;
    final name = c.personName(comment.person);
    return ListTile(
      leading: opens
          ? CircleAvatar(child: Text(name.characters.first))
          : const SizedBox(width: 40),
      titleAlignment: ListTileTitleAlignment.top,
      // A run's later comments stand close under its first.
      minTileHeight: 0,
      minVerticalPadding: 4,
      title: opens
          ? Text(
              '$name${w.dot}${w.clock(minuteOfDay(comment.at))}',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          : null,
      subtitle: Text(w.text(comment.text), style: theme.textTheme.bodyLarge),
    );
  }
}

// A form's rows have no container of their own: their words start on the
// column's edge, as the headings and the label chips above them do, and what
// stands at their end ends with the fields' icons. A field's icon stands in a
// 48 box at its end, 24 in; a checkbox's 40 box stands there too (4 in, its
// 18 box ending 15 in), and a switch's track ends with that box (its 60 box,
// the track 4 inside it, 11 in).
const _checkInset = EdgeInsetsDirectional.only(end: 4);
const _switchInset = EdgeInsetsDirectional.only(end: 11);

/// A date as M3's outlined date field: its label in the outline, the date as
/// its value and a calendar at its end. A press anywhere on it, or Enter,
/// opens the picker, as Project's select opens its menu.
class _DateField extends StatefulWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onPressed,
  });
  final String label;
  final String value;
  final VoidCallback onPressed;
  @override
  State<_DateField> createState() => _DateFieldState();
}

class _DateFieldState extends State<_DateField> {
  bool focused = false, hovered = false;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Semantics(
      button: true,
      // The ink well's own focus and press go with the words it excludes,
      // so the node holds them: a screen reader follows Tab onto the field.
      focusable: true,
      focused: focused,
      label: widget.label,
      value: widget.value,
      onTap: widget.onPressed,
      excludeSemantics: true,
      child: InkWell(
        onTap: widget.onPressed,
        onFocusChange: (on) => setState(() => focused = on),
        onHover: (on) => setState(() => hovered = on),
        // The field's own outline shows hover and focus, as a select's does.
        focusColor: const Color(0x00000000),
        hoverColor: const Color(0x00000000),
        borderRadius: BorderRadius.circular(4),
        child: InputDecorator(
          isFocused: focused,
          isHovering: hovered,
          decoration: InputDecoration(
            labelText: widget.label,
            border: const OutlineInputBorder(),
            suffixIcon: const Icon(Icons.calendar_today),
          ),
          // In a text field's type, so it stands as tall as the fields.
          child: Text(
            widget.value,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ),
    ),
  );
}

class _Editor extends StatelessWidget {
  const _Editor(this.desk, this.draft, {this.titled = false, super.key});
  final _Desk desk;
  final TaskDraft draft;

  /// Whether it names a new task over its form, where no bar does.
  final bool titled;

  /// The widest the form and the comments stand, so the words keep to a
  /// line one can read; the tabs and their rule stand over them, on the
  /// form's edges.
  static const double _measure = 720;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => ListenableBuilder(
      listenable: draft,
      builder: (context, _) {
        final c = desk.c,
            w = c.words,
            t = draft.task,
            errors = draft.submitted
                ? draft.errors(w)
                : const <String, String>{};
        final commenting = !draft.isNew && c.taskView == TaskView.comments;
        final spare = math.max(0.0, box.maxWidth - _measure);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!draft.isNew && MediaQuery.sizeOf(context).width >= 600)
              _crumbs(context, draft.original),
            // A new task has nothing to say yet: its form alone.
            // The tabs and their rule end where the fields do: across the
            // whole pane, Comments' badge stood past the form's edge.
            if (!draft.isNew)
              Padding(
                padding: EdgeInsetsDirectional.only(start: 18, end: 18 + spare),
                child: _TaskTabs(
                  labels: [w.details, w.comments],
                  view: c,
                  unread: c.unread(t.id),
                ),
              ),
            Expanded(
              child: commenting
                  ? _comments(context, spare)
                  : SingleChildScrollView(
                      // Every row built at once, as a form's are, so a screen
                      // reader finds the files at the foot without scrolling.
                      padding: EdgeInsetsDirectional.fromSTEB(
                        18,
                        18,
                        18 + spare,
                        18,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (titled && draft.isNew) ...[
                            desk.heading(w.newTask),
                            const SizedBox(height: 8),
                          ],
                          Text(
                            t.id,
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            initialValue: w.text(t.title),
                            decoration: InputDecoration(
                              labelText: w.title,
                              errorText: errors['title'],
                              border: const OutlineInputBorder(),
                            ),
                            onChanged: (v) => draft.title(v, w.language),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            initialValue: w.text(t.notes),
                            minLines: 3,
                            maxLines: 8,
                            decoration: InputDecoration(
                              labelText: w.notes,
                              border: const OutlineInputBorder(),
                            ),
                            onChanged: (v) => draft.notes(v, w.language),
                          ),
                          // One rhythm down the form: 14 between fields (a select stands 7
                          // inside its own room), so no floating label sits on the row above.
                          const SizedBox(height: 7),
                          _Option(w.project, t.project, {
                            for (final p in projects) p.id: w.text(p.name),
                          }, (v) => draft.edit(t.copyWith(project: v))),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            child: Autocomplete<Person>(
                              initialValue: TextEditingValue(
                                text: c.personName(t.assignee),
                              ),
                              displayStringForOption: (p) => w.text(p.name),
                              // The field still holding the chosen name lists the whole team:
                              // opened, it is a choice; only typed words narrow it.
                              optionsBuilder: (q) =>
                                  q.text == c.personName(t.assignee)
                                  ? team
                                  : team.where(
                                      (p) => w
                                          .text(p.name)
                                          .toLowerCase()
                                          .contains(q.text.toLowerCase()),
                                    ),
                              fieldViewBuilder: (ctx, ctl, focus, submit) =>
                                  TextField(
                                    controller: ctl,
                                    focusNode: focus,
                                    // M3's editable exposed dropdown: the arrow Project's select
                                    // draws, so the two pickers read as one kind of field.
                                    decoration: InputDecoration(
                                      labelText: w.assignee,
                                      border: const OutlineInputBorder(),
                                      suffixIcon: const Icon(
                                        Icons.arrow_drop_down,
                                      ),
                                    ),
                                    onSubmitted: (_) => submit(),
                                  ),
                              onSelected: (p) =>
                                  draft.edit(t.copyWith(assignee: p.id)),
                            ),
                          ),
                          _DateField(
                            label: w.due,
                            value: w.shortDate(t.due),
                            onPressed: () async {
                              final v = await showDatePicker(
                                context: context,
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2100),
                                initialDate: t.due,
                                // The study's day, not the machine's: the app runs on a
                                // fixed morning, and the picker rings the day it calls today.
                                currentDate: studyToday,
                              );
                              if (context.mounted && v != null) draft.setDue(v);
                            },
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            child: TextFormField(
                              initialValue: w.number(t.estimate),
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp('[0-9٠-٩０-９]'),
                                ),
                              ],
                              decoration: InputDecoration(
                                labelText: w.estimate,
                                errorText: errors['estimate'],
                                border: const OutlineInputBorder(),
                              ),
                              onChanged: (v) => draft.edit(
                                t.copyWith(estimate: w.parseMinutes(v) ?? 0),
                              ),
                            ),
                          ),
                          _Option(w.priority, t.priority, {
                            for (final p in Priority.values)
                              p: w.priorityName(p),
                          }, (v) => draft.edit(t.copyWith(priority: v))),
                          Text(w.labels),
                          Wrap(
                            spacing: 8,
                            children: [
                              for (final label in Label.values)
                                FilterChip(
                                  label: Text(w.labelName(label)),
                                  selected: t.labels.contains(label),
                                  onSelected: (_) => draft.toggle(label),
                                ),
                            ],
                          ),
                          CheckboxListTile(
                            contentPadding: _checkInset,
                            title: Text(w.done),
                            value: t.done,
                            onChanged: (v) => draft.edit(t.copyWith(done: v)),
                          ),
                          SwitchListTile(
                            contentPadding: _switchInset,
                            title: Text(w.reminder),
                            value: t.reminder,
                            onChanged: (v) =>
                                draft.edit(t.copyWith(reminder: v)),
                          ),
                          if (t.reminder)
                            ListTile(
                              contentPadding: _checkInset,
                              title: Text(w.reminderTime),
                              subtitle: Text(w.clock(t.reminderMinute)),
                              onTap: () async {
                                final v = await showTimePicker(
                                  context: context,
                                  initialTime: TimeOfDay(
                                    hour: t.reminderMinute ~/ 60,
                                    minute: t.reminderMinute % 60,
                                  ),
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
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: FilledButton.icon(
                              onPressed: draft.dirty ? desk.save : null,
                              icon: const Icon(Icons.check),
                              label: Text(w.save),
                            ),
                          ),
                          if (!draft.isNew) ...[
                            const SizedBox(height: 24),
                            _attachments(context, draft.original),
                            const SizedBox(height: 16),
                            _facts(context, draft.original),
                          ],
                        ],
                      ),
                    ),
            ),
            if (commenting) _writeComment(context, spare),
          ],
        );
      },
    ),
  );

  /// Up from the task, as its breadcrumb goes: to Projects, or with
  /// [project] to that project's page.
  Future<void> _up([String? project]) async {
    if (!await desk.mayLeave() || !desk.mounted) return;
    final c = desk.c;
    project == null ? c.navigate(Place.projects) : c.showProject(project);
  }

  /// Where the task is: Projects, its project, its title. Material has no
  /// breadcrumb of its own: text buttons and chevrons make one.
  Widget _crumbs(BuildContext context, Task t) {
    final c = desk.c, w = c.words, theme = Theme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final step = Icon(
      rtl ? Icons.chevron_left : Icons.chevron_right,
      size: 18,
      color: theme.colorScheme.onSurfaceVariant,
    );
    final title = w.text(t.title);
    return Semantics(
      container: true,
      label: w.breadcrumb,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(6, 8, 18, 0),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            TextButton(onPressed: _up, child: Text(w.projects)),
            step,
            TextButton(
              onPressed: () => _up(t.project),
              child: Text(c.projectName(t.project)),
            ),
            step,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                title,
                semanticsLabel: '$title${w.listSeparator}${w.currentPage}',
                style: theme.textTheme.labelLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// A file's thumbnail, and while it is on its way, how far it has got
  /// over it.
  Widget _thumb(BuildContext context, Attachment a) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 56,
      height: 42,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: a.picture == null
                // A file with no picture shows its kind's glyph.
                ? ColoredBox(
                    color: scheme.surfaceContainerHighest,
                    child: Icon(
                      a.kind == AttachmentKind.document
                          ? Icons.description_outlined
                          : Icons.hide_image_outlined,
                      size: 22,
                      color: scheme.onSurfaceVariant,
                    ),
                  )
                : Image(image: a.picture!, fit: BoxFit.cover),
          ),
          if (a.uploading)
            Center(
              child: SizedBox.square(
                dimension: 26,
                child: CircularProgressIndicator(
                  value: a.sent,
                  strokeWidth: 3,
                  backgroundColor: scheme.surfaceContainerHighest,
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// A file of the task: on its way, how far it has got and a key to stop
  /// it; there, a row that opens it in the viewer.
  Widget _file(BuildContext context, Attachment a, List<Attachment> shown) {
    final c = desk.c, w = c.words;
    final tile = ListTile(
      contentPadding: EdgeInsets.zero,
      leading: ExcludeSemantics(child: _thumb(context, a)),
      title: Text(w.text(a.name)),
      subtitle: Text(
        a.uploading
            ? w.uploading(a.sent)
            : '${w.fileSize(a.size)}${w.dot}${c.personName(a.person)}',
      ),
      trailing: a.uploading
          ? IconButton(
              icon: const Icon(Icons.close),
              tooltip: w.cancelUpload,
              onPressed: () => c.removeAttachment(a.id),
            )
          : null,
      onTap: a.uploading ? null : () => _view(context, shown, shown.indexOf(a)),
    );
    // One row to a screen reader, the file's name and then what it says of
    // it; while it goes up, the key that stops it stands apart.
    return a.uploading ? tile : MergeSemantics(child: tile);
  }

  /// The task's files and the place to add more: the key opens the
  /// device's chooser, and on the web files can be let go on the card.
  Widget _attachments(BuildContext context, Task t) {
    final c = desk.c, w = c.words, theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final phone = MediaQuery.sizeOf(context).width < 600;
    final files = c.attachments(t.id);
    final shown = [
      for (final a in files)
        if (!a.uploading) a,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Semantics(
          header: true,
          child: Text(w.attachments, style: theme.textTheme.titleMedium),
        ),
        FileDropTarget(
          onDrop: (dropped) => c.attach(t.id, dropped),
          builder: (_, over) => Card.outlined(
            margin: EdgeInsets.zero,
            color: over ? scheme.secondaryContainer : null,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                spacing: 12,
                children: [
                  Text(
                    takesDroppedFiles && !phone ? w.dropFiles : w.attachHelp,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => c.addFiles(t.id),
                    icon: const Icon(Icons.attach_file),
                    label: Text(w.addFiles),
                  ),
                ],
              ),
            ),
          ),
        ),
        for (final a in files) _file(context, a, shown),
      ],
    );
  }

  /// The task's facts, to look up rather than edit: each term beside its
  /// value, or over it where large text leaves the term too little room.
  Widget _facts(BuildContext context, Task t) {
    final c = desk.c, w = c.words, theme = Theme.of(context);
    final now = c.repository.now();
    final tracked = c.trackedOn(t.id, now);
    final rows = [
      (w.createdBy, c.personName(t.createdBy)),
      (w.created, w.stamp(t.created, now)),
      (w.lastEdited, w.stamp(t.edited, now)),
      (w.timeTracked, tracked == 0 ? w.noTimeYet : w.duration(tracked)),
    ];
    final term = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final value = theme.textTheme.bodyLarge;
    return LayoutBuilder(
      builder: (context, box) {
        final beside =
            box.maxWidth >= MediaQuery.textScalerOf(context).scale(360);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (name, said) in rows)
              MergeSemantics(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: beside
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 16,
                          children: [
                            Expanded(flex: 2, child: Text(name, style: term)),
                            Expanded(flex: 3, child: Text(said, style: value)),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 2,
                          children: [
                            Text(name, style: term),
                            Text(said, style: value),
                          ],
                        ),
                ),
              ),
          ],
        );
      },
    );
  }

  /// Opens the viewer on [shown]'s file at [index].
  Future<void> _view(BuildContext context, List<Attachment> shown, int index) =>
      showDialog<void>(
        context: context,
        builder: (_) => _Viewer(
          c: desk.c,
          files: shown,
          start: index,
          onRemove: (a) => _remove(context, a),
        ),
      );

  /// Takes [a] off the task, with a snackbar that puts it back.
  void _remove(BuildContext context, Attachment a) {
    final c = desk.c, w = c.words;
    final removed = c.removeAttachment(a.id);
    if (removed == null || !context.mounted) return;
    _say(
      context,
      w.fileRemoved(w.text(a.name)),
      action: SnackBarAction(
        label: w.undo,
        onPressed: () => c.restoreAttachment(removed),
      ),
    );
  }

  Widget _comments(BuildContext context, double spare) {
    final c = desk.c, w = c.words, id = draft.task.id;
    final theme = Theme.of(context);
    if (c.thread(id).isEmpty) return Center(child: Text(w.noComments));
    return SingleChildScrollView(
      padding: EdgeInsetsDirectional.only(top: 12, bottom: 12, end: spare),
      child: TaskThread(
        model: c,
        task: id,
        gaps: (run: 0, turn: 8, day: 16),
        day: (_, name) => Text(
          name,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        bubble: (_, item) => _CommentRow(c, item),
      ),
    );
  }

  Widget _writeComment(BuildContext context, double spare) {
    final c = desk.c, w = c.words;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(16, 16, 16 + spare, 16),
      child: CommentField(
        onSend: (text) => c.comment(draft.task.id, text),
        builder: (_, text, send) => TextField(
          controller: text,
          minLines: 1,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: w.writeComment,
            border: const OutlineInputBorder(),
            // Off until there are words to send, as M3's icon buttons
            // show it: on-surface at 38%. The decorator gives its suffix
            // keys one colour whatever their state, so the key names its
            // own off colour.
            suffixIcon: ListenableBuilder(
              listenable: text,
              builder: (context, _) => IconButton(
                tooltip: w.send,
                onPressed: text.text.trim().isEmpty ? null : send,
                disabledColor: Theme.of(context).colorScheme.onSurface
                    .withValues(alpha: 0.38),
                icon: const Icon(Icons.send),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A task's files, one at a time: a swipe, the arrow keys or the keys
/// beside them turn to the next, and the marks under them say where it is.
/// A file there is no picture of shows what it is.
class _Viewer extends StatefulWidget {
  const _Viewer({
    required this.c,
    required this.files,
    required this.start,
    required this.onRemove,
  });
  final StintController c;
  final List<Attachment> files;
  final int start;
  final ValueChanged<Attachment> onRemove;

  @override
  State<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends State<_Viewer> with SingleTickerProviderStateMixin {
  late final pages = PageController(initialPage: widget.start);
  // Material marks a run of pages with TabPageSelector's dots, which
  // follow a tab controller.
  late final marks = TabController(
    length: widget.files.length,
    initialIndex: widget.start,
    vsync: this,
  );
  late int page = widget.start;

  @override
  void dispose() {
    pages.dispose();
    marks.dispose();
    super.dispose();
  }

  void go(int to) {
    if (to < 0 || to >= widget.files.length) return;
    pages.animateToPage(
      to,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOutCubicEmphasized,
    );
  }

  Widget _slide(Attachment a) {
    final w = widget.c.words, scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: w.text(a.name),
      image: a.picture != null,
      child: AttachmentPicture(
        a,
        fit: BoxFit.contain,
        fallback: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Icon(
                a.kind == AttachmentKind.document
                    ? Icons.description_outlined
                    : Icons.hide_image_outlined,
                size: 40,
                color: scheme.onSurfaceVariant,
              ),
              Text(
                '${fileType(a)}${w.dot}${w.noPreview}',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c, w = c.words, files = widget.files;
    final theme = Theme.of(context), scheme = theme.colorScheme;
    final size = MediaQuery.sizeOf(context);
    final phone = size.width < 600;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // The picture as large as the window leaves room for, past the
    // dialog's margins and its padding.
    final fit = viewerWidth(context, chrome: 360, inset: 96, widest: 720);
    final width = phone ? fit : math.max(fit, math.min(480.0, size.width - 96));
    final a = files[page.clamp(0, files.length - 1)];
    void remove() {
      Navigator.pop(context);
      widget.onRemove(a);
    }

    // One removal, one treatment on a phone and a desktop: a dialog's text
    // button, in the error colour.
    final removal = TextButton.styleFrom(foregroundColor: scheme.error);

    void shut() => Navigator.pop(context);
    final small = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final where = files.length * 24 <= width
        ? Semantics(
            label: w.fileOf(page + 1, files.length),
            child: ExcludeSemantics(
              child: TabPageSelector(
                controller: marks,
                indicatorSize: 8,
                color: scheme.outlineVariant,
                selectedColor: scheme.primary,
                borderStyle: BorderStyle.none,
              ),
            ),
          )
        : Text(
            w.fileOf(page + 1, files.length),
            textAlign: TextAlign.center,
            style: small,
          );
    return CallbackShortcuts(
      // Wherever the focus is in the viewer (the picture, a key), the arrows
      // turn the files the way the words read.
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            go(rtl ? page + 1 : page - 1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            go(rtl ? page - 1 : page + 1),
      },
      child: Dialog(
        insetPadding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: size.height - 48),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: width,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  Text(w.text(a.name), style: theme.textTheme.headlineSmall),
                  Focus(
                    autofocus: true,
                    child: SizedBox(
                      height: width * 3 / 4,
                      child: PageView.builder(
                        controller: pages,
                        itemCount: files.length,
                        onPageChanged: (i) => setState(() {
                          page = i;
                          marks.index = i;
                        }),
                        itemBuilder: (_, i) => _slide(files[i]),
                      ),
                    ),
                  ),
                  // A phone swipes; a desktop has keys either side.
                  if (phone)
                    Center(child: where)
                  else
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(
                            rtl ? Icons.chevron_right : Icons.chevron_left,
                          ),
                          tooltip: w.previousFile,
                          onPressed: page > 0 ? () => go(page - 1) : null,
                        ),
                        Expanded(child: Center(child: where)),
                        IconButton(
                          icon: Icon(
                            rtl ? Icons.chevron_left : Icons.chevron_right,
                          ),
                          tooltip: w.nextFile,
                          onPressed: page < files.length - 1
                              ? () => go(page + 1)
                              : null,
                        ),
                      ],
                    ),
                  Text(
                    '${w.fileSize(a.size)}${w.dot}'
                    '${w.addedBy(c.personName(a.person), a.at, c.repository.now())}',
                    style: small,
                  ),
                  // M3's dialog keys: each as wide as its words, at the end,
                  // on a phone too.
                  OverflowBar(
                    alignment: MainAxisAlignment.end,
                    overflowAlignment: OverflowBarAlignment.end,
                    spacing: 8,
                    overflowSpacing: 8,
                    children: [
                      TextButton(
                        style: removal,
                        onPressed: remove,
                        child: Text(w.removeFile),
                      ),
                      FilledButton(onPressed: shut, child: Text(w.close)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
