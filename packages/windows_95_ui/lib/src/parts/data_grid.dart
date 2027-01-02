import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'choices.dart';
import 'common.dart';
import 'menu.dart';
import 'open_menu.dart';
import 'skeleton.dart';
import 'toast.dart';
import 'tone.dart';
import 'tooltip.dart';

/// A table of thousands of rows, whose cells can be selected, copied and changed
/// as in a spreadsheet. For some dozens of rows use a [Win95Table].
///
/// Give it a height. A press on a heading sorts, and with [onLayoutChanged] people
/// arrange the columns. They select cells and copy them for a spreadsheet. With
/// [onRowsChanged] they type over cells and paste.
///
/// The controller's `groupBy` makes groups with totals,
/// [RawDataGridController.tree] shows things that hold others, and
/// [RawDataGridController.lazy] has the rows of a server.
///
/// ```dart
/// Win95DataGrid<({String task, double hours})>(
///   controller: entries,
///   semanticLabel: 'Time entries',
/// )
/// ```
///
/// {@category Lists}
class Win95DataGrid<R extends Object> extends StatefulWidget {
  /// A grid of the rows in [controller].
  const Win95DataGrid({
    super.key,
    required this.controller,
    this.semanticLabel,
    this.layout = const RawTableLayout(),
    this.onLayoutChanged,
    this.onRowsChanged,
    this.cellBuilder,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// Holds the rows and the columns. You create it and dispose it.
  final RawDataGridController<R> controller;

  /// What a screen reader calls the grid.
  final String? semanticLabel;

  /// The widths and the order people chose, and the columns they hid, as
  /// [onLayoutChanged] gave them.
  final RawTableLayout layout;

  /// Called with the new layout when people have changed it. Null: they can't.
  final ValueChanged<RawTableLayout>? onLayoutChanged;

  /// Called with the rows that people have changed, all at once for what they
  /// paste. Keep each `after` in the place of its `before` and give the
  /// controller the new rows, which needs a `rowKey` for it. Null: the grid is
  /// only to read, unless the controller saves the changes itself
  /// ([RawDataGridController.savesChanges]). See [RawDataGrid.onRowsChanged].
  final ValueChanged<List<RawDataGridChange<R>>>? onRowsChanged;

  /// Builds a cell in place of its text, such as a [Win95Tag]; return null for a
  /// cell with its text. A yes or no shows a tick without it, or a checkbox where
  /// people can change it.
  final Widget? Function(BuildContext context, RawDataGridCell<R> cell)?
  cellBuilder;

  /// The focus of the grid; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it comes, if nothing else has it.
  final bool autofocus;

  /// Its style, over [Win95ThemeData.tableStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`.
  final Win95Style? style;

  @override
  State<Win95DataGrid<R>> createState() => _Win95DataGridState<R>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawDataGridController<R>>('controller', controller),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<RawTableLayout>(
          'layout',
          layout,
          defaultValue: const RawTableLayout(),
        ),
      )
      ..add(ObjectFlagProperty.has('onLayoutChanged', onLayoutChanged))
      ..add(ObjectFlagProperty.has('onRowsChanged', onRowsChanged))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}

class _Win95DataGridState<R extends Object> extends State<Win95DataGrid<R>> {
  final GlobalKey _stack = GlobalKey();

  // The heading whose menu is open, and the rows of that menu.
  (Rect, List<Win95MenuEntry>)? _menu;

  Win95StyleOf _lookOf(Win95ThemeData theme, Set<WidgetState> states) =>
      Win95StyleOf([widget.style, theme.tableStyle], states);

  TextStyle _wordsOf(BuildContext context) {
    final theme = Win95Theme.of(context);
    return _lookOf(theme, const {}).text(theme.textTheme.body);
  }

  // A cell with its lines at the end and at the foot, as on squared paper.
  Widget _cellBox(
    BuildContext context, {
    required Color fill,
    required Set<WidgetState> states,
    RawDataGridPin? pinned,
    bool isFoot = false,
    bool hasMark = false,
    int start = 5,
    bool isNumber = false,
    AlignmentGeometry? alignment,
    Widget? child,
  }) {
    final c = Win95Theme.of(context).colors;
    final over = states.contains(WidgetState.scrolledUnder);
    final strong = over ? c.fieldText : c.divider;
    final times = win95TimesOf(context, _wordsOf(context));
    return Win95Paint(
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        canvas
          ..rect(0, 0, w, h, fill)
          ..rect(0, h - 1, w, 1, c.divider);
        final atStart = pinned == RawDataGridPin.end && over;
        canvas.rect(
          atStart ? 0 : w - 1,
          0,
          1,
          h,
          atStart || pinned == RawDataGridPin.start ? strong : c.divider,
        );
        // Raised, with its dark line over that of the last row.
        if (isFoot) {
          canvas
            ..rect(0, -1, w, 1, c.shadow)
            ..rect(0, 0, w, 1, c.light);
        }
        // The mark of a cell with something wrong, also for those who don't see
        // the red.
        if (hasMark) {
          for (var row = 0; row < 6 * times; row++) {
            final wide = 6 * times - row;
            canvas.rect(w - 1 - wide, row, wide, 1, c.error);
          }
        }
      },
      child: win95Padding(
        context,
        child == null
            ? const SizedBox.expand()
            : Align(
                alignment:
                    alignment ??
                    (isNumber
                        ? AlignmentDirectional.centerEnd
                        : AlignmentDirectional.centerStart),
                child: child,
              ),
        start: start,
        end: start == 0 ? 0 : 6,
        bottom: 1,
      ),
    );
  }

  Widget _heading(BuildContext context, RawDataGridHeading<R> heading) {
    final c = Win95Theme.of(context).colors;
    final RawDataGridHeading(:column, :sort, :states) = heading;
    final words = _wordsOf(context);
    final times = win95TimesOf(context, words);
    final pressed =
        states.contains(WidgetState.pressed) &&
        !states.contains(WidgetState.dragged);
    final selects = column.selectsRows;
    final label = selects
        ? _selectAll(context, heading)
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: win95Label(
                  context,
                  column.labelWidget ?? Text(column.label),
                  style: words,
                  color: c.text,
                ),
              ),
              if (sort != null)
                win95SortArrow(
                  context,
                  ascending: sort == RawSortDirection.ascending,
                  times: times,
                ),
            ],
          );
    return Win95Paint(
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        canvas.rect(0, 0, w, h, c.face);
        pressed
            ? canvas.outline(0, 0, w, h, c.shadow)
            : canvas.edge(Win95Edge.button, c);
      },
      foregroundPainter: (canvas) {
        if (!states.contains(WidgetState.focused)) return;
        canvas.dots(3, 3, canvas.width - 6, canvas.height - 6, c.text);
      },
      child: win95Padding(
        context,
        Align(
          alignment: selects
              ? Alignment.center
              : column.numeric
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: pressed && label != null
              ? win95Shift(context, 1, 1, label)
              : label,
        ),
        start: selects ? 0 : 6,
        end: selects ? 0 : 6,
      ),
    );
  }

  Widget? _selectAll(BuildContext context, RawDataGridHeading<R> heading) =>
      switch (heading.selection) {
        null => null,
        final selection => ExcludeFocus(
          child: Win95Checkbox(
            value: switch (selection) {
              RawDataTableSelection.all => true,
              RawDataTableSelection.some => null,
              RawDataTableSelection.none => false,
            },
            tristate: true,
            onChanged: switch (heading.onSelectAll) {
              null => null,
              final select => (_) => select(),
            },
          ),
        ),
      };

  // The words stand where they do in the cell, which is [row] high. Several lines
  // and what is wrong go over the rows below.
  Widget _editor(
    BuildContext context,
    RawDataGridEditor<R> editor,
    double row,
  ) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final look = _lookOf(theme, const {WidgetState.focused});
    final words = look.text(theme.textTheme.body);
    final error = editor.errorText;
    return Win95Paint(
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        canvas
          ..rect(0, 0, w, h, look.backgroundColor ?? c.field)
          ..outline(0, 0, w, h, error == null ? c.fieldText : c.error);
      },
      child: win95Padding(
        context,
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: row - grid.size(1)),
              child: Align(
                heightFactor: 1,
                child: DefaultTextStyle.merge(
                  style: words.copyWith(
                    color: look.foregroundColor ?? c.fieldText,
                  ),
                  child: editor.field,
                ),
              ),
            ),
            if (error != null)
              win95Padding(
                context,
                win95Label(
                  context,
                  Text(error),
                  style: theme.textTheme.caption,
                  color: c.error,
                  maxLines: null,
                ),
                bottom: 4,
              ),
          ],
        ),
        start: 5,
        end: 6,
        bottom: 1,
      ),
    );
  }

  Color _fillOf(Win95ThemeData theme, Color ground, Set<WidgetState> states) =>
      states.contains(WidgetState.selected) ? theme.colors.rangeField : ground;

  // The box that opens a group or a row of a tree, with the space before it. A
  // row that holds nothing keeps the space, so that all names stand in a line.
  Widget _opener(
    BuildContext context, {
    required int depth,
    required bool isOpen,
    required VoidCallback? onTap,
  }) {
    final c = Win95Theme.of(context).colors;
    final grid = Win95Grid.of(context);
    final times = win95TimesOf(context, _wordsOf(context));
    final touched = Win95Theme.isTouched(context);
    // Small, and in the middle of the room that a finger needs.
    final (before, after) = touched ? (14, 20) : (5, 6);
    final start = before + depth * 16 * times;
    final box = Win95Paint(
      painter: (canvas) {
        if (onTap == null) return;
        win95PlusBox(
          canvas,
          c,
          at: (start, (canvas.height - 9 * times) ~/ 2),
          isOpen: isOpen,
          times: times,
        );
      },
      child: SizedBox(
        width: grid.size(start + 9 * times + after),
        height: double.infinity,
      ),
    );
    return onTap == null
        ? box
        : GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: onTap,
            child: box,
          );
  }

  // How wide the column of checkboxes is, in pixels.
  static int _boxes(BuildContext context) =>
      Win95Theme.isTouched(context) ? 44 : 28;

  // A cell of a group's line, or of the line with the totals.
  Widget _summary(BuildContext context, RawDataGridSummary<R> summary) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final RawDataGridSummary(:column, :states, :label, :text) = summary;
    final bold = _wordsOf(context).copyWith(fontWeight: FontWeight.w700);
    final isFoot = summary.groupedBy == null;
    final words = RawWidgetsLocalizations.of(context);
    final ink = c.fieldText;
    // A sum that is wider than its column is smaller, never cut.
    final total = text.isEmpty
        ? null
        : FittedBox(
            fit: BoxFit.scaleDown,
            child: win95Label(context, Text(text), style: bold, color: ink),
          );
    final name = label == null
        ? null
        : Row(
            children: [
              if (!isFoot)
                _opener(
                  context,
                  depth: summary.depth,
                  isOpen: summary.isOpen,
                  onTap: summary.onToggle,
                )
              else
                // In a line with the names, not with the boxes before them.
                SizedBox(
                  width: Win95Grid.of(context)
                      .size(5 + (column.selectsRows ? _boxes(context) : 0)),
                ),
              Flexible(
                child: win95Label(
                  context,
                  Text(label),
                  style: bold,
                  color: ink,
                ),
              ),
              if (!isFoot)
                win95Padding(
                  context,
                  win95Label(
                    context,
                    Text(
                      '(${words.formatDecimal(summary.rowCount)})',
                      semanticsLabel: words.rowCountLabel(summary.rowCount),
                    ),
                    style: _wordsOf(context),
                    color: c.secondaryText,
                  ),
                  start: 5,
                ),
              if (total != null) ...[
                const Spacer(),
                win95Padding(context, total, start: 5, end: 6),
              ],
            ],
          );
    final cell = _cellBox(
      context,
      fill: _fillOf(theme, c.face, states),
      states: states,
      pinned: column.pinned,
      isFoot: isFoot,
      isNumber: column.numeric,
      start: name == null ? 5 : 0,
      child: name ?? total,
    );
    return summary.onToggle == null
        ? cell
        : GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: summary.onToggle,
            child: cell,
          );
  }

  // A cell whose row isn't there yet.
  Widget _placeholder(
    BuildContext context,
    RawDataGridPlaceholder<R> placeholder,
  ) {
    final theme = Win95Theme.of(context);
    final RawDataGridPlaceholder(:column, :states, :index) = placeholder;
    return _cellBox(
      context,
      fill: _fillOf(
        theme,
        _lookOf(theme, states).backgroundColor ?? theme.colors.field,
        states,
      ),
      states: states,
      pinned: column.pinned,
      isNumber: column.numeric,
      child: !placeholder.isLate
          ? null
          : FractionallySizedBox(
              // As words are: not all as long.
              widthFactor: column.numeric
                  ? .4
                  : .4 + (index * 7 + column.label.hashCode) % 6 / 10,
              child: Win95Skeleton.text(style: widget.style),
            ),
    );
  }

  // In place of the first row that couldn't be loaded.
  Widget _failure(BuildContext context, VoidCallback retry, double row) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    return Win95Paint(
      painter: (canvas) => canvas
        ..rect(
          0,
          0,
          canvas.width,
          canvas.height,
          _lookOf(theme, const {}).backgroundColor ?? c.field,
        )
        ..rect(0, canvas.height - 1, canvas.width, 1, c.divider),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: row),
        child: win95Padding(
          context,
          Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: RawWrap(
              spacing: Win95Grid.of(context).size(10),
              runSpacing: Win95Grid.of(context).size(4),
              children: [
                win95Beside(
                  context,
                  const Win95ToneSign(Win95Tone.critical),
                  win95Label(
                    context,
                    Text(words.searchFailedMessage),
                    style: _wordsOf(context),
                    color: c.fieldText,
                    maxLines: null,
                  ),
                  _wordsOf(context),
                ),
                Win95Button(
                  onPressed: retry,
                  child: Text(words.retryButtonLabel),
                ),
              ],
            ),
          ),
          start: 5,
          top: 4,
          end: 6,
          bottom: 5,
        ),
      ),
    );
  }

  Widget _cell(BuildContext context, RawDataGridCell<R> cell) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final RawDataGridCell(:column, :states, :text, :depth) = cell;
    final look = _lookOf(theme, states);
    final error = cell.errorText;
    final ink = look.foregroundColor ?? c.fieldText;
    final selects = column.selectsRows;
    final child =
        widget.cellBuilder?.call(context, cell) ??
        switch (cell.value) {
          final bool yes when cell.onChanged != null => ExcludeFocus(
            child: Win95Checkbox(
              value: yes,
              semanticLabel: column.label,
              onChanged: (value) => cell.onChanged!(value!),
            ),
          ),
          true => Semantics(
            label: text,
            child: Win95Paint(
              size: (7, 7),
              painter: (canvas) =>
                  canvas.bitmap(win95Tick, 0, 0, ink, directional: false),
            ),
          ),
          false => Semantics(label: text),
          _ => win95Label(
            context,
            Text(text),
            style: look.text(theme.textTheme.body),
            color: ink,
          ),
        };
    final box = _cellBox(
      context,
      fill: _fillOf(theme, look.backgroundColor ?? c.field, states),
      states: states,
      pinned: column.pinned,
      hasMark: error != null,
      isNumber: column.numeric,
      alignment: selects ? Alignment.center : null,
      start: selects || depth != null ? 0 : 5,
      child: depth == null
          ? child
          : Row(
              children: [
                _opener(
                  context,
                  depth: depth,
                  isOpen: cell.isOpen,
                  onTap: cell.onToggle,
                ),
                Expanded(
                  child: Align(
                    alignment: column.numeric
                        ? AlignmentDirectional.centerEnd
                        : AlignmentDirectional.centerStart,
                    child: child,
                  ),
                ),
              ],
            ),
    );
    return error == null ? box : Win95Tooltip(message: error, child: box);
  }

  // Unless there is another by now.
  static void _takeAway(RawToastController? message) {
    if (message != null && !message.isReplaced) message.dismiss();
  }

  // Says that changes weren't saved: by now people may be elsewhere.
  void _refused(List<RawDataGridRefusal<R>> refusals) {
    final words = RawWidgetsLocalizations.of(context), first = refusals.first;
    final isLost = first.error != null;
    final action = isLost
        ? words.retryButtonLabel
        : first.edit == null
        ? null
        : words.editButtonLabel;
    final message = showWin95Toast(
      context,
      Text(
        [
          words.saveFailedMessage,
          if (refusals.length > 1)
            words.rowCountLabel(refusals.length)
          else if (!isLost)
            first.errorText,
        ].join(': '),
      ),
      actionLabel: action == null ? null : Text(action),
      onAction: isLost ? widget.controller.retry : first.edit,
    );
    unawaited(
      Future.wait([for (final refusal in refusals) refusal.settled])
          .then((_) => _takeAway(message)),
    );
  }

  // Says that rows are loaded for what people do, and then how it went.
  Future<void> _fetching(RawDataGridFetch fetch) async {
    final words = RawWidgetsLocalizations.of(context);
    final rows = switch (fetch.rowCount) {
      final count? => words.rowCountLabel(count),
      null => null,
    };
    final busy = !fetch.isLoading
        ? null
        : showWin95Toast(
            context,
            Text([words.loadingLabel, ?rows].join(': ')),
            persist: true,
          );
    final went = await fetch.result;
    if (!mounted) return;
    void say(String message, [String? action]) => showWin95Toast(
      context,
      Text(message),
      actionLabel: action == null ? null : Text(action),
      onAction: action == null ? null : fetch.again,
    );
    _takeAway(busy);
    switch (went) {
      case RawDataGridFetchResult.done when fetch.copies:
        say(words.copiedLabel);
      case RawDataGridFetchResult.done || RawDataGridFetchResult.cancelled:
        break;
      case RawDataGridFetchResult.late:
        // The press on the button is what the browser asks for.
        say(rows ?? words.loadingLabel, words.copyButtonLabel);
      case RawDataGridFetchResult.failed:
        say(words.searchFailedMessage, words.retryButtonLabel);
      case RawDataGridFetchResult.tooMany:
        say(words.rowLimitLabel(RawDataGridFetch.rowLimit));
    }
  }

  // Hides the column whose heading was pressed, and shows and hides all others.
  void _chooseColumns(BuildContext heading, String id) {
    final words = RawWidgetsLocalizations.of(heading);
    final choices = RawTableColumns.choicesOf(heading);
    final box = heading.findRenderObject()! as RenderBox;
    final all = _stack.currentContext!.findRenderObject()! as RenderBox;
    // An & before a letter would underline it.
    String plain(String label) => label.replaceAll('&', '&&');
    String nameOf(RawTableColumnChoice choice) =>
        choice.column.label ?? choice.column.id;
    setState(
      () => _menu = (
        box.localToGlobal(Offset.zero, ancestor: all) & box.size,
        [
          for (final choice in choices)
            if (choice.column.id == id && choice.onPressed != null) ...[
              Win95MenuEntry(
                label: plain(words.tableMenuHideLabel(nameOf(choice))),
                onPressed: choice.onPressed,
              ),
              const Win95MenuEntry.divider(),
            ],
          for (final choice in choices)
            Win95MenuEntry(
              label: plain(nameOf(choice)),
              checked: choice.shown,
              onPressed: choice.onPressed,
            ),
          const Win95MenuEntry.divider(),
          Win95MenuEntry(
            label: plain(words.tableMenuShowAllLabel),
            onPressed: RawTableColumns.showAllOf(heading),
          ),
        ],
      ),
    );
  }

  List<Win95MenuEntry> _commands(RawWidgetsLocalizations words) {
    final controller = widget.controller;
    final canChange = widget.onRowsChanged != null || controller.savesChanges;
    final touched = Win95Theme.isTouched(context);
    // In words on a Mac too: the letters here have no signs for its keys.
    String? shortcut(SingleActivator keys) =>
        touched ? null : rawShortcutLabel(context, keys, appleSymbols: false);
    final apple = switch (RawPlatformScope.of(context)) {
      TargetPlatform.macOS || TargetPlatform.iOS => true,
      _ => false,
    };
    String? command(LogicalKeyboardKey key) =>
        shortcut(SingleActivator(key, meta: apple, control: !apple));
    return [
      if (canChange)
        Win95MenuEntry(
          label: words.cutButtonLabel,
          shortcut: command(LogicalKeyboardKey.keyX),
          onPressed: () => unawaited(controller.cut()),
        ),
      Win95MenuEntry(
        label: words.copyButtonLabel,
        shortcut: command(LogicalKeyboardKey.keyC),
        onPressed: () => unawaited(controller.copy()),
      ),
      if (canChange) ...[
        Win95MenuEntry(
          label: words.pasteButtonLabel,
          shortcut: command(LogicalKeyboardKey.keyV),
          onPressed: () => unawaited(controller.paste()),
        ),
        const Win95MenuEntry.divider(),
        Win95MenuEntry(
          label: words.clearButtonTooltip,
          shortcut: shortcut(const SingleActivator(LogicalKeyboardKey.delete)),
          onPressed: controller.clear,
        ),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final touched = Win95Theme.isTouched(context);
    final words = RawWidgetsLocalizations.of(context);
    final line = win95LineOf(context, _wordsOf(context));
    final room = touched ? 10 * win95TimesOf(context, _wordsOf(context)) : 0;
    final row = grid.size(win95RowHeight(context, line + 5 + room));
    final heading = grid.size(win95RowHeight(context, line + 6 + room));
    final controller = widget.controller;
    final table = RawDataGrid<R>(
      controller: controller,
      semanticLabel: widget.semanticLabel,
      rowExtent: row,
      headingExtent: heading,
      layout: widget.layout,
      onLayoutChanged: widget.onLayoutChanged,
      onChooseColumns: _chooseColumns,
      motion: RawMotion.none,
      selectionExtent: grid.size(_boxes(context)),
      edgeExtent: grid.size(touched ? 20 : 8),
      headingBuilder: _heading,
      cellBuilder: _cell,
      summaryBuilder: _summary,
      placeholderBuilder: _placeholder,
      failureBuilder: (context, _, retry) => _failure(context, retry, row),
      rangeBuilder: (context, states) => Win95Paint(
        painter: (canvas) {
          final w = canvas.width, h = canvas.height;
          final ink = states.contains(WidgetState.focused)
              ? c.fieldText
              : c.isDark
              ? c.light
              : c.shadow;
          canvas
            ..outline(0, 0, w, h, ink)
            ..outline(1, 1, w - 2, h - 2, ink);
        },
        child: const SizedBox.expand(),
      ),
      handleBuilder: (context) => Win95Paint(
        size: (13, 13),
        painter: (canvas) => canvas
          ..rect(0, 0, 13, 13, c.field)
          ..rect(1, 1, 11, 11, c.fieldText),
      ),
      onRowsChanged: widget.onRowsChanged,
      onLeftOut: (count) =>
          showWin95Toast(context, Text(words.valuesLeftOutLabel(count))),
      onFetch: (fetch) => unawaited(_fetching(fetch)),
      onRefused: _refused,
      editorBuilder: (context, editor) => _editor(context, editor, row),
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
    );
    return Win95Paint(
      painter: (canvas) => win95ListFrame(
        canvas,
        c,
        ground: _lookOf(theme, const {}).backgroundColor ?? c.field,
      ),
      child: win95Padding(
        context,
        Stack(
          key: _stack,
          fit: StackFit.passthrough,
          children: [
            Win95ContextMenu(
              semanticLabel: widget.semanticLabel,
              regionLabel: widget.semanticLabel,
              entries: _commands(words),
              child: Stack(
                fit: StackFit.passthrough,
                children: [
                  table,
                  PositionedDirectional(
                    top: heading,
                    start: 0,
                    end: 0,
                    child: ListenableBuilder(
                      listenable: controller,
                      builder: (context, _) => controller.rowCount > 0
                          ? const SizedBox.shrink()
                          : win95Padding(
                              context,
                              win95Label(
                                context,
                                Text(words.noResultsLabel),
                                style: _wordsOf(context),
                                color: c.secondaryText,
                              ),
                              start: 6,
                              top: 8,
                              end: 6,
                            ),
                    ),
                  ),
                ],
              ),
            ),
            if (_menu case (final at, final entries)?)
              Positioned.fromRect(
                rect: at,
                child: Win95OpenMenu(
                  key: ValueKey(at),
                  entries: entries,
                  semanticLabel: words.tableMenuLabel,
                  onClosed: () {
                    if (mounted) setState(() => _menu = null);
                  },
                ),
              ),
          ],
        ),
        start: 2,
        top: 2,
        end: 2,
        bottom: 2,
      ),
    );
  }
}
