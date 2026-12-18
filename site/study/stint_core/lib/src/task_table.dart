import 'package:ui_core/ui_core.dart';

import 'controller.dart';
import 'models.dart';
import 'words.dart';

/// The Tasks table's columns, in order, by id.
const taskColumnIds = ['title', 'project', 'assignee', 'due', 'estimate'];

/// The heading of the Tasks table's column [id].
String taskHeading(StintWords w, String id) => switch (id) {
  'title' => w.title,
  'project' => w.project,
  'assignee' => w.assignee,
  'due' => w.due,
  _ => w.estimateHeading,
};

/// What a press on the heading of column [id] sorts tasks by.
Comparable<Object?> Function(Task) taskSortKey(StintController c, String id) =>
    switch (id) {
      'title' => (t) => c.words.text(t.title).toLowerCase(),
      'project' => (t) => c.projectName(t.project),
      'assignee' => (t) => c.personName(t.assignee),
      'due' => (t) => t.due,
      _ => (t) => t.estimate,
    };

/// The Tasks table's behaviour on a data table controller of tasks (ui_core's,
/// or a design system's own): the rows the list shows
/// ([StintController.visible]), sorted again by a press on a heading, 50 to a
/// page while the Done filter is on (done tasks pile up without end, and pages
/// keep a stable place), and picked as the list's Select picks them. The
/// selection stays the controller's, so the commands on picked tasks are the
/// same in both views.
///
/// A class that mixes it in calls [follow] once made.
mixin TaskRows on RawDataTableController<Task> {
  /// Rows to a page while the Done filter is on.
  static const donePageSize = 50;

  /// The app's controller, whose tasks it shows.
  StintController get c;

  String _filtered = '';
  String? _anchor;

  /// The page size for [c]'s filters.
  static int? pageSizeOf(StintController c) =>
      c.filters.status == TaskStatus.done ? donePageSize : null;

  static String _filtersOf(StintController c) {
    final f = c.filters;
    return [
      f.status,
      f.sort,
      f.search.trim(),
      ...f.projects,
      ...f.assignees,
      ...f.labels,
    ].join('|');
  }

  /// Starts following [c]'s tasks and filters.
  void follow() {
    _filtered = _filtersOf(c);
    c.addListener(_follow);
  }

  /// What column [id] says of [task], in the app's language.
  String textOf(Task task, String id) {
    final w = c.words;
    return switch (id) {
      'title' => w.text(task.title),
      'project' => c.projectName(task.project),
      'assignee' => c.personName(task.assignee),
      'due' => w.shortDate(task.due),
      _ => w.duration(task.estimate),
    };
  }

  /// [textOf] for a column.
  String text(Task task, RawDataColumn<Task> column) => textOf(task, column.id);

  /// Whether the sorted column runs smallest first, as a heading's arrow
  /// shows it.
  bool get ascending => sortDirection == RawSortDirection.ascending;

  void _follow() {
    final size = pageSizeOf(c);
    if (size != pageSize) pageSize = size;
    rows = c.visible;
    // Other filters show other rows: back to their first page.
    final filtered = _filtersOf(c);
    if (filtered != _filtered) {
      _filtered = filtered;
      goToPage(0);
    }
  }

  @override
  bool isSelected(Task row) => c.selected.contains(row.id);

  @override
  int get selectedCount => c.selected.length;

  @override
  List<Task> get selectedRows => [
    for (final t in c.data.tasks)
      if (isSelected(t)) t,
  ];

  @override
  void toggle(Task row, {bool extend = false}) {
    final anchor = _anchor;
    if (extend && anchor != null) {
      final ids = [for (final t in filteredRows) t.id];
      final a = ids.indexOf(anchor), b = ids.indexOf(row.id);
      if (a >= 0 && b >= 0) {
        c.pick(ids.sublist(a < b ? a : b, (a < b ? b : a) + 1));
        return;
      }
    }
    _anchor = row.id;
    c.toggleSelection(row.id);
  }

  @override
  void togglePage() => c.pick([
    for (final t in pageRows) t.id,
  ], on: pageSelection != RawDataTableSelection.all);

  @override
  void selectAll() => c.selectResults();

  @override
  void clearSelection() {
    _anchor = null;
    c.pick(c.selected, on: false);
  }

  @override
  void dispose() {
    c.removeListener(_follow);
    super.dispose();
  }
}

/// The Tasks table on ui_core's controller, for a design system whose table
/// takes it.
class TaskTable extends RawDataTableController<Task> with TaskRows {
  TaskTable(this.c)
    : super(
        rows: c.visible,
        rowKey: (t) => t.id,
        pageSize: TaskRows.pageSizeOf(c),
        columns: [for (final id in taskColumnIds) TaskColumn(c, id)],
      ) {
    follow();
  }

  /// Rows to a page while the Done filter is on.
  static const donePageSize = TaskRows.donePageSize;

  @override
  final StintController c;
}

/// A column of the Tasks table whose heading follows the app's language.
class TaskColumn extends RawDataColumn<Task> {
  TaskColumn(this.c, String id)
    : super(
        id: id,
        label: '',
        sortKey: taskSortKey(c, id),
        numeric: id == 'estimate',
      );

  final StintController c;

  @override
  String get label => taskHeading(c.words, id);
}
