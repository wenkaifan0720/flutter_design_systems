/// A table whose rows can be sorted, filtered, selected and shown in pages.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'disclosure.dart';
import 'internal/double_click.dart';
import 'internal/extend_range.dart';
import 'internal/in_view.dart';
import 'internal/key_owner.dart';
import 'internal/page_of_rows.dart';
import 'internal/titled_words.dart';
import 'internal/web_semantics.dart';
import 'localizations.dart';
import 'motion.dart';
import 'pressable.dart';
import 'pressable_heading.dart';

/// The direction of a sort.
///
/// {@category Data display}
enum RawSortDirection {
  /// Smallest first.
  ascending,

  /// Largest first.
  descending,
}

/// A column of a [RawDataTable].
///
/// {@category Data display}
@immutable
class RawDataColumn<R> {
  /// A column with an [id] and the heading [label]. With a [sortKey] the user
  /// can sort by it.
  const RawDataColumn({
    required this.id,
    required this.label,
    this.sortKey,
    this.numeric = false,
    this.labelWidget,
  });

  /// The name of the column for the controller, such as in
  /// [RawDataTableController.sortBy].
  final String id;

  /// The heading.
  final String label;

  /// Shown in place of [label]; null shows [label]. A screen reader still reads
  /// [label].
  final Widget? labelWidget;

  /// The value of a row to sort by; null for a column that can't be sorted.
  final Comparable<Object?> Function(R row)? sortKey;

  /// Whether it holds numbers, for you to align them at the end.
  final bool numeric;

  /// Whether a press on its heading sorts the table.
  bool get sortable => sortKey != null;
}

/// How much of a page is selected, for a "Select all" checkbox.
///
/// {@category Data display}
enum RawDataTableSelection {
  /// No row.
  none,

  /// Some rows.
  some,

  /// All rows.
  all,
}

/// Holds the rows of a [RawDataTable], and how they are filtered, sorted,
/// selected and divided into pages. You create it and dispose it.
///
/// ```dart
/// RawDataTableController<String>(
///   rows: const ['a', 'b'],
///   columns: [
///     RawDataColumn<String>(id: 'name', label: 'Name', sortKey: (row) => row),
///   ],
/// )
/// ```
///
/// {@category Data display}
class RawDataTableController<R> extends ChangeNotifier {
  /// A table of [rows] with [columns].
  ///
  /// [rowKey] gives a row a key that stays the same when you replace the rows,
  /// so that it stays selected; null uses the row itself. Null for [pageSize]
  /// shows all rows on one page.
  RawDataTableController({
    required List<R> rows,
    required this.columns,
    Object Function(R row)? rowKey,
    int? pageSize,
    this.filter,
    this.cycleToUnsorted = true,
  }) : _rows = List.of(rows),
       _key = rowKey ?? ((R row) => row as Object),
       _perPage = pageSize;

  /// The columns, in order.
  final List<RawDataColumn<R>> columns;

  /// Whether [query] matches a row; null keeps every row.
  final bool Function(R row, String query)? filter;

  /// Whether a third press on a heading ends the sorting. When false, it sorts
  /// ascending again.
  final bool cycleToUnsorted;

  final Object Function(R row) _key;
  List<R> _rows;
  int? _perPage;
  int _page = 0;
  String _query = '';
  String? _sortColumn;
  RawSortDirection _direction = RawSortDirection.ascending;
  final Set<Object> _selected = {};
  final Set<Object> _expanded = {};
  // Where a range starts, and where it ends now.
  Object? _anchor, _lead;
  List<R>? _view;

  /// All rows, not filtered and not sorted.
  List<R> get rows => List.unmodifiable(_rows);

  /// Replaces the rows. Those with the same key stay selected and open.
  set rows(List<R> rows) {
    _rows = List.of(rows);
    final keys = {for (final r in _rows) _key(r)};
    _selected.retainWhere(keys.contains);
    _expanded.retainWhere(keys.contains);
    _changed(keepPage: true);
  }

  /// The text that filters the rows.
  String get query => _query;

  /// Filters the rows by [query] and goes to the first page.
  set query(String query) {
    if (query == _query) return;
    _query = query;
    _changed();
  }

  /// The id of the sorted column; null for none.
  String? get sortColumn => _sortColumn;

  /// The direction of the sort.
  RawSortDirection get sortDirection => _direction;

  /// How the column [id] is sorted; null when it isn't.
  RawSortDirection? sortOf(String id) => id == _sortColumn ? _direction : null;

  /// Does what a press on the heading of the column [id] does: sorts ascending,
  /// then descending, then ends the sorting ([cycleToUnsorted]).
  void sort(String id) {
    final column = columns.firstWhere((c) => c.id == id);
    if (!column.sortable) return;
    if (_sortColumn != id) {
      _sortColumn = id;
      _direction = RawSortDirection.ascending;
    } else if (_direction == RawSortDirection.ascending) {
      _direction = RawSortDirection.descending;
    } else if (cycleToUnsorted) {
      _sortColumn = null;
      _direction = RawSortDirection.ascending;
    } else {
      _direction = RawSortDirection.ascending;
    }
    _changed();
  }

  /// Sorts by the column [id] in [direction]. Null ends the sorting.
  void sortBy(
    String? id, [
    RawSortDirection direction = RawSortDirection.ascending,
  ]) {
    _sortColumn = id;
    _direction = direction;
    _changed();
  }

  /// The rows of all pages, filtered and sorted.
  List<R> get filteredRows {
    final cached = _view;
    if (cached != null) return cached;
    final f = filter;
    final kept = [
      for (final r in _rows)
        if (_query.isEmpty || f == null || f(r, _query)) r,
    ];
    final id = _sortColumn;
    if (id != null) {
      final key = columns.firstWhere((c) => c.id == id).sortKey!;
      final order = {for (var i = 0; i < kept.length; i++) _key(kept[i]): i};
      final sign = _direction == RawSortDirection.ascending ? 1 : -1;
      kept.sort((a, b) {
        final c = _compare(key(a), key(b)) * sign;
        return c != 0 ? c : order[_key(a)]!.compareTo(order[_key(b)]!);
      });
    }
    return _view = List.unmodifiable(kept);
  }

  static int _compare(Comparable<Object?>? a, Comparable<Object?>? b) {
    if (a == null) return b == null ? 0 : 1;
    if (b == null) return -1;
    return a.compareTo(b);
  }

  /// The number of rows on a page; null for all rows on one page.
  int? get pageSize => _perPage;

  /// Changes the number of rows on a page. The first row shown stays in view.
  set pageSize(int? size) {
    final first = _page * (_perPage ?? 0);
    _perPage = size;
    _page = size == null ? 0 : first ~/ size;
    _changed(keepPage: true);
  }

  /// The page shown, from 0.
  int get page => _page;

  /// The number of pages, at least 1.
  int get pageCount {
    final size = _perPage;
    if (size == null || filteredRows.isEmpty) return 1;
    return (filteredRows.length + size - 1) ~/ size;
  }

  /// Shows [page], or the nearest one that exists.
  void goToPage(int page) {
    final p = page.clamp(0, pageCount - 1);
    if (p == _page) return;
    _page = p;
    notifyListeners();
  }

  /// The rows of the page shown.
  List<R> get pageRows {
    final size = _perPage;
    if (size == null) return filteredRows;
    final start = _page * size;
    if (start >= filteredRows.length) return const [];
    return filteredRows.sublist(
      start,
      (start + size).clamp(0, filteredRows.length),
    );
  }

  /// Whether [row] is selected.
  bool isSelected(R row) => _selected.contains(_key(row));

  /// The selected rows, in the order of the table. Those that are filtered out
  /// come last.
  List<R> get selectedRows {
    final shown = [
      for (final r in filteredRows)
        if (isSelected(r)) r,
    ];
    if (shown.length == _selected.length) return shown;
    final keys = {for (final r in shown) _key(r)};
    return [
      ...shown,
      for (final r in _rows)
        if (isSelected(r) && !keys.contains(_key(r))) r,
    ];
  }

  /// The key of each selected row. In a `RawDataGridController.lazy` also of those
  /// that aren't loaded any more, such as after people have sorted.
  Set<Object> get selectedKeys => Set.unmodifiable(_selected);

  /// Selects [rows], or deselects them, and leaves all others as they are.
  @internal
  void setSelected(Iterable<R> rows, {required bool selected}) {
    final keys = rows.map(_key).toList();
    if (keys.isNotEmpty) {
      _anchor = keys.first;
      _lead = keys.last;
    }
    selected ? _selected.addAll(keys) : _selected.removeAll(keys);
    notifyListeners();
  }

  /// The number of selected rows.
  int get selectedCount => _selected.length;

  /// Selects [row], or deselects it. With [extend], as with Shift, it selects
  /// all rows from the last one toggled to this one, in place of the range
  /// before.
  void toggle(R row, {bool extend = false}) {
    final key = _key(row);
    final anchor = _anchor;
    if (extend && anchor != null) {
      final range = extendRange(
        [for (final r in filteredRows) _key(r)],
        _selected,
        anchor: anchor,
        lead: _lead,
        to: key,
      );
      if (range != null) {
        _selected
          ..clear()
          ..addAll(range);
        _lead = key;
        notifyListeners();
        return;
      }
    }
    if (!_selected.remove(key)) _selected.add(key);
    _anchor = _lead = key;
    notifyListeners();
  }

  /// How much of the page shown is selected, for a "Select all" checkbox.
  RawDataTableSelection get pageSelection {
    final page = pageRows;
    final n = page.where(isSelected).length;
    if (n == 0) return RawDataTableSelection.none;
    return n == page.length
        ? RawDataTableSelection.all
        : RawDataTableSelection.some;
  }

  /// Selects all rows of the page shown, or deselects them when all are
  /// selected.
  void togglePage() {
    final keys = [for (final r in pageRows) _key(r)];
    if (pageSelection == RawDataTableSelection.all) {
      _selected.removeAll(keys);
    } else {
      _selected.addAll(keys);
    }
    notifyListeners();
  }

  /// Selects all rows that aren't filtered out, on every page.
  void selectAll() {
    _selected.addAll([for (final r in filteredRows) _key(r)]);
    notifyListeners();
  }

  /// Clears the selection.
  void clearSelection() {
    _selected.clear();
    _anchor = null;
    notifyListeners();
  }

  /// Whether [row] is open, with the content of [RawDataTable.detailBuilder]
  /// below it.
  bool isExpanded(R row) => _expanded.contains(_key(row));

  /// Opens [row], or closes it.
  void toggleExpanded(R row) {
    final key = _key(row);
    if (!_expanded.remove(key)) _expanded.add(key);
    notifyListeners();
  }

  /// Opens every row, on every page.
  void expandAll() {
    _expanded.addAll([for (final r in _rows) _key(r)]);
    notifyListeners();
  }

  /// Closes every row.
  void collapseAll() {
    _expanded.clear();
    notifyListeners();
  }

  void _changed({bool keepPage = false}) {
    _view = null;
    _page = keepPage ? _page.clamp(0, pageCount - 1) : 0;
    notifyListeners();
  }
}

/// What [RawDataTable.rowBuilder] gets to draw a row.
///
/// {@category Data display}
@immutable
class RawDataRowDetails<R> {
  /// Made by the table.
  const RawDataRowDetails({
    required this.row,
    required this.index,
    required this.selected,
    required this.states,
    required this.toggle,
    this.isExpanded = false,
    this.toggleExpanded,
  });

  /// The row's data.
  final R row;

  /// The place of the row on the page, from 0.
  final int index;

  /// Whether it is selected.
  final bool selected;

  /// The row's states; [WidgetState.focused] while the keyboard is on it.
  final Set<WidgetState> states;

  /// Selects or deselects the row, for a checkbox in it. In a table that isn't
  /// [RawDataTable.selectable] it calls [RawDataTable.onActivate].
  final VoidCallback toggle;

  /// Whether it is open, with its content below.
  final bool isExpanded;

  /// Opens or closes the row, for an arrow at its start. Null when it has
  /// nothing to open.
  final VoidCallback? toggleExpanded;
}

/// Builds the heading of [column]. [sort] is null when the table isn't sorted
/// by it.
///
/// {@category Data display}
typedef RawDataTableHeaderBuilder<R> = Widget Function(
  BuildContext context,
  RawDataColumn<R> column,
  RawSortDirection? sort,
  Set<WidgetState> states,
);

/// Builds what an open row shows round its content [detail]. [animation] goes
/// from 0 to 1 as it opens, and back as it closes.
///
/// {@category Data display}
typedef RawDataTableDetailRowBuilder<R> = Widget Function(
  BuildContext context,
  RawDataRowDetails<R> row,
  Widget detail,
  Animation<double> animation,
);

/// A table of the rows that [controller] holds, one page at a time, below a row
/// of headings.
///
/// A press on a heading sorts. A press on a row selects it, or calls
/// [onActivate] when the table isn't [selectable]. With [detailBuilder] a row
/// can open to show more. Tab reaches the rows once, and Up and Down move
/// between them.
///
/// It is as high as its rows, so put it in a scroll view.
///
/// ```dart
/// RawDataTable<String>(
///   controller: controller,
///   headerBuilder: (context, column, sort, states) => Text(column.label),
///   cellBuilder: (context, row, column) => Text(row),
///   rowBuilder: (context, row, cells) => Row(children: cells),
/// )
/// ```
///
/// {@category Data display}
class RawDataTable<R> extends StatefulWidget {
  /// A table of the rows in [controller].
  const RawDataTable({
    super.key,
    required this.controller,
    required this.headerBuilder,
    required this.cellBuilder,
    required this.rowBuilder,
    this.headerRowBuilder,
    this.selectable = true,
    this.onActivate,
    this.sortedHint,
    this.mouseCursor,
    this.detailBuilder,
    this.detailRowBuilder,
    this.viewportWidth,
    this.motion = const RawMotion.spring(dampingRatio: 1, stiffness: 500),
  });

  /// Holds the rows, and which are shown and selected. You create it and
  /// dispose it.
  final RawDataTableController<R> controller;

  /// The mouse cursor over a row and a heading that sorts; a
  /// [WidgetStateMouseCursor] can differ by state. Null uses the click cursor
  /// over what can be pressed.
  final MouseCursor? mouseCursor;

  /// Builds a heading.
  final RawDataTableHeaderBuilder<R> headerBuilder;

  /// Builds a cell.
  final Widget Function(BuildContext context, R row, RawDataColumn<R> column)
  cellBuilder;

  /// Builds a row round its cells.
  final Widget Function(
    BuildContext context,
    RawDataRowDetails<R> row,
    List<Widget> cells,
  )
  rowBuilder;

  /// Builds the row of headings; null gives all of them the same width.
  final Widget Function(BuildContext context, List<Widget> cells)?
  headerRowBuilder;

  /// Whether a press or Space selects a row.
  final bool selectable;

  /// Called with a row on Enter and on a double click, and on a press when the
  /// table isn't [selectable].
  final ValueChanged<R>? onActivate;

  /// What a screen reader hears after the heading of the sorted column; null
  /// uses [RawWidgetsLocalizations.dataTableSortedHint].
  final String Function(RawSortDirection direction)? sortedHint;

  /// Builds the content of an open row; return null for a row with nothing to
  /// open. It is called for every row of the page, so do slow work in the
  /// widget you return.
  final Widget? Function(BuildContext context, R row)? detailBuilder;

  /// Shows the content of a row as it opens and closes; null lets its height
  /// grow and shrink.
  final RawDataTableDetailRowBuilder<R>? detailRowBuilder;

  /// The visible width, when the table is wider and scrolls sideways. The
  /// content of an open row then has this width and stays in view. Null makes
  /// it as wide as the table.
  final double? viewportWidth;

  /// How a row opens and closes.
  final RawMotion motion;

  @override
  State<RawDataTable<R>> createState() => _RawDataTableState<R>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<MouseCursor>(
        'mouseCursor',
        mouseCursor,
        defaultValue: null,
      ),
    );
    properties
      ..add(
        DiagnosticsProperty<RawDataTableController<R>>(
          'controller',
          controller,
        ),
      )
      ..add(
        ObjectFlagProperty<RawDataTableHeaderBuilder<R>>.has(
          'headerBuilder',
          headerBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, R row, RawDataColumn<R> column)
        >.has('cellBuilder', cellBuilder),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(
            BuildContext context,
            RawDataRowDetails<R> row,
            List<Widget> cells,
          )
        >.has('rowBuilder', rowBuilder),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, List<Widget> cells)
        >.has('headerRowBuilder', headerRowBuilder),
      )
      ..add(
        FlagProperty(
          'selectable',
          value: selectable,
          ifFalse: 'selectable: false',
          defaultValue: true,
        ),
      )
      ..add(ObjectFlagProperty<ValueChanged<R>>.has('onActivate', onActivate))
      ..add(
        ObjectFlagProperty<String Function(RawSortDirection direction)>.has(
          'sortedHint',
          sortedHint,
        ),
      )
      ..add(
        ObjectFlagProperty<Widget? Function(BuildContext context, R row)>.has(
          'detailBuilder',
          detailBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<RawDataTableDetailRowBuilder<R>>.has(
          'detailRowBuilder',
          detailRowBuilder,
        ),
      )
      ..add(DoubleProperty('viewportWidth', viewportWidth, defaultValue: null))
      ..add(
        DiagnosticsProperty<RawMotion>(
          'motion',
          motion,
          defaultValue: const RawMotion.spring(dampingRatio: 1, stiffness: 500),
        ),
      );
  }
}

class _SelectPageIntent extends Intent {
  const _SelectPageIntent();
}

class _OpenRowIntent extends Intent {
  const _OpenRowIntent();
}

// Ctrl+A or Command+A on a row: selects the page. In a row's detail the keys
// are the detail's own, a text field's there.
class _SelectPageAction extends Action<_SelectPageIntent> {
  _SelectPageAction({required this.select, required this.applies});

  final VoidCallback select;
  final bool Function() applies;

  @override
  bool isEnabled(_SelectPageIntent intent) => applies();

  @override
  void invoke(_SelectPageIntent intent) => select();
}

class _RawDataTableState<R> extends State<RawDataTable<R>> {
  final List<FocusNode> _nodes = [];
  final DoubleClick _clicks = DoubleClick();
  int _current = 0;
  // Whether the press that is on is the mouse's.
  bool _mouse = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(RawDataTable<R> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_changed);
      widget.controller.addListener(_changed);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    _clicks.cancel();
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  void _changed() => setState(() {});

  void _syncNodes(int count) {
    while (_nodes.length < count) {
      _nodes.add(FocusNode(debugLabel: 'RawDataTable row ${_nodes.length}'));
    }
    while (_nodes.length > count) {
      _nodes.removeLast().dispose();
    }
    if (_current >= count) _current = count == 0 ? 0 : count - 1;
    for (var i = 0; i < _nodes.length; i++) {
      _nodes[i].skipTraversal = i != _current;
    }
  }

  void _move(int to) {
    if (_nodes.isEmpty) return;
    final i = to.clamp(0, _nodes.length - 1);
    setState(() => _current = i);
    final node = _nodes[i]..requestFocus();
    if (node.context case final row?) showRow(row);
  }

  // Whether the keys are the rows', and not those of something in a detail.
  bool get _onRow =>
      widget.detailBuilder == null || _nodes.any((node) => node.hasFocus);

  // Whether a press on a row that has something inside opens it.
  bool get _pressOpens => !widget.selectable && widget.onActivate == null;

  void _press(R row, int index, {bool? extend, bool opens = false}) {
    setState(() => _current = index);
    if (opens) {
      widget.controller.toggleExpanded(row);
    } else if (widget.selectable) {
      widget.controller.toggle(
        row,
        extend: extend ?? HardwareKeyboard.instance.isShiftPressed,
      );
    } else {
      widget.onActivate?.call(row);
    }
  }

  // A press on the row [row] itself. The second one of a double click opens it
  // and leaves it selected or not, as it was before.
  void _pressRow(R row, int index, {required bool opens}) {
    final mouse = _mouse, open = widget.onActivate;
    _mouse = false;
    _press(row, index, opens: opens);
    if (widget.selectable &&
        open != null &&
        _clicks.isSecond(widget.controller._key(row), mouse: mouse)) {
      open(row);
    }
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (!_onRow) return KeyEventResult.ignored;
    final key = event.logicalKey;
    // Control+Home is the first row, as in a spreadsheet.
    final ends =
        key == LogicalKeyboardKey.home || key == LogicalKeyboardKey.end;
    if (isShortcutHeld && !ends) return KeyEventResult.ignored;
    final rows = widget.controller.pageRows;
    if (key == LogicalKeyboardKey.arrowDown) {
      _move(_current + 1);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      _move(_current - 1);
    } else if (key == LogicalKeyboardKey.pageDown ||
        key == LogicalKeyboardKey.pageUp) {
      final page = pageOfRows([
        for (final node in _nodes) node.context?.findRenderObject(),
      ]);
      _move(_current + (key == LogicalKeyboardKey.pageDown ? page : -page));
    } else if (key == LogicalKeyboardKey.home) {
      _move(0);
    } else if (key == LogicalKeyboardKey.end) {
      _move(_nodes.length - 1);
    } else if (key == LogicalKeyboardKey.space &&
        HardwareKeyboard.instance.isShiftPressed &&
        widget.selectable &&
        _current < rows.length) {
      if (event is KeyDownEvent) {
        _press(rows[_current], _current, extend: true);
      }
    } else if ((key == LogicalKeyboardKey.arrowRight ||
            key == LogicalKeyboardKey.arrowLeft) &&
        _current < rows.length &&
        widget.detailBuilder?.call(context, rows[_current]) != null) {
      final rtl = Directionality.of(context) == TextDirection.rtl;
      final open = (key == LogicalKeyboardKey.arrowRight) != rtl;
      final row = rows[_current];
      if (widget.controller.isExpanded(row) == open) {
        return KeyEventResult.ignored;
      }
      widget.controller.toggleExpanded(row);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  Widget _header(BuildContext context, RawDataColumn<R> column) {
    final c = widget.controller;
    final sort = c.sortOf(column.id);
    if (!column.sortable) {
      return Semantics(
        container: true,
        header: true,
        child: widget.headerBuilder(context, column, null, const {}),
      );
    }
    // A heading you can press, with its sort.
    return RawPressableHeading(
      child: RawButton(
        onPressed: () => c.sort(column.id),
        mouseCursor: widget.mouseCursor,
        semanticLabel: column.label,
        semanticValue: sort == null
            ? null
            : (widget.sortedHint ??
                  RawWidgetsLocalizations.of(context)
                      .dataTableSortedHint)(sort),
        excludeSemantics: true,
        builder: (context, states, _) =>
            widget.headerBuilder(context, column, sort, states),
      ),
    );
  }

  Widget _row(BuildContext context, R row, int i) {
    final c = widget.controller;
    final selected = c.isSelected(row);
    final activate = widget.onActivate;
    final detail = widget.detailBuilder?.call(context, row);
    final opens = detail != null && _pressOpens;
    void toggleExpanded() {
      setState(() => _current = i);
      c.toggleExpanded(row);
    }

    RawDataRowDetails<R> details([Set<WidgetState> states = const {}]) =>
        RawDataRowDetails(
          row: row,
          index: i,
          selected: selected,
          states: states,
          toggle: () => _press(row, i),
          isExpanded: detail != null && c.isExpanded(row),
          toggleExpanded: detail == null ? null : toggleExpanded,
        );
    final pressable = RawButton(
      focusNode: _nodes[i],
      onPressed: () => _pressRow(row, i, opens: opens),
      mouseCursor: widget.mouseCursor,
      selected: selected,
      semanticSelected: widget.selectable ? selected : null,
      checked: widget.selectable ? selected : null,
      role: widget.selectable
          ? RawButtonRole.checkbox
          : activate != null || opens
          ? RawButtonRole.button
          : RawButtonRole.none,
      shortcuts: activate != null && widget.selectable
          ? const {
              SingleActivator(LogicalKeyboardKey.enter, includeRepeats: false):
                  _OpenRowIntent(),
            }
          : null,
      actions: activate != null && widget.selectable
          ? {
              _OpenRowIntent: CallbackAction<_OpenRowIntent>(
                onInvoke: (_) => activate(row),
              ),
            }
          : null,
      builder: (context, states, _) =>
          widget.rowBuilder(context, details(states), [
            // A row is read as one. The first cell is its name, and the others
            // say what they are. A browser knows a table by itself.
            for (final (i, column) in c.columns.indexed)
              if (i == 0 || RawWebSemantics.inBrowser)
                widget.cellBuilder(context, row, column)
              else
                TitledWords.of(
                  column.label,
                  widget.cellBuilder(context, row, column),
                ),
          ]),
    );
    final button = Listener(
      key: ValueKey<Object>(c._key(row)),
      onPointerDown: (down) => _mouse = down.kind == PointerDeviceKind.mouse,
      child: pressable,
    );
    if (detail == null) return button;
    final words = RawWidgetsLocalizations.of(context);
    return RawDisclosure(
      key: ValueKey<Object>(c._key(row)),
      expanded: c.isExpanded(row),
      // A press that opens it says so; else it has an action of its own.
      enabled: opens,
      motion: widget.motion,
      headerBuilder: (context, _) => opens
          ? button
          : Semantics(
              customSemanticsActions: {
                CustomSemanticsAction(
                  label: c.isExpanded(row)
                      ? words.expandedIconTapHint
                      : words.collapsedIconTapHint,
                ): toggleExpanded,
              },
              child: button,
            ),
      bodyBuilder: (context, region) {
        final inside =
            widget.detailRowBuilder?.call(
              context,
              details(),
              detail,
              region.animation,
            ) ??
            SizeTransition(
              sizeFactor: region.animation,
              alignment: Alignment.topCenter,
              child: SizedBox(width: double.infinity, child: detail),
            );
        return switch (widget.viewportWidth) {
          null => inside,
          final width => InView(width: width, child: inside),
        };
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final rows = c.pageRows;
    _syncNodes(rows.length);
    final header = [for (final column in c.columns) _header(context, column)];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        widget.headerRowBuilder?.call(context, header) ??
            Row(children: [for (final h in header) Expanded(child: h)]),
        Shortcuts(
          shortcuts: const {
            SingleActivator(LogicalKeyboardKey.keyA, control: true):
                _SelectPageIntent(),
            SingleActivator(LogicalKeyboardKey.keyA, meta: true):
                _SelectPageIntent(),
          },
          // The keys alone: no empty semantics node of its own between the
          // table and its rows.
          includeSemantics: false,
          child: Actions(
            actions: {
              _SelectPageIntent: _SelectPageAction(
                applies: () => _onRow,
                select: () => widget.selectable ? c.togglePage() : null,
              ),
            },
            child: Focus(
              canRequestFocus: false,
              skipTraversal: true,
              includeSemantics: false,
              onKeyEvent: _key,
              child: FocusTraversalGroup(
                policy: ReadingOrderTraversalPolicy(
                  requestFocusCallback: FocusTraversalGroup.maybeOf(context)
                      ?.requestFocusCallback,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < rows.length; i++)
                      _row(context, rows[i], i),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
