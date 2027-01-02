/// A table of thousands of rows whose cells people can select, copy and change.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../icons.dart';
import '../localizations.dart';
import '../parts/cap_label.dart';
import '../parts/corners.dart';
import '../parts/menu_rows.dart';
import '../parts/subtle.dart';
import '../parts/well.dart';
import '../parts/windows.dart';
import '../styled.dart';
import '../theme.dart';
import 'button/button.dart';
import 'checkbox/checkbox.dart';
import 'input/field_core.dart';
import 'pressable/pressable.dart';
import 'table/table.dart';
import 'toast.dart';
import 'tooltip/tooltip.dart';

// The types of the grid, so that a screen needs the barrel alone.
export 'package:ui_core/ui_core.dart'
    show
        RawDataGridCell,
        RawDataGridChange,
        RawDataGridColumn,
        RawDataGridController,
        RawDataGridGroup,
        RawDataGridPin,
        RawDataGridRange,
        RawDataGridRequest,
        RawDataGridResponse,
        RawDataGridSaved,
        RawMoney,
        RawSortDirection,
        RawTableLayout;

/// A table of thousands of rows that scrolls down under its headings and
/// sideways. For some dozens of rows use a [Fluent2DataGrid].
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
/// Fluent2TableView<({String task, double hours})>(controller: entries, semanticLabel: 'Time entries')
/// ```
class Fluent2TableView<R extends Object> extends StatefulWidget {
  /// A grid of the rows in [controller].
  const Fluent2TableView({
    required this.controller,
    this.semanticLabel,
    this.layout = const RawTableLayout(),
    this.onLayoutChanged,
    this.onRowsChanged,
    this.cellBuilder,
    this.size = Fluent2TableSize.medium,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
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

  /// Builds a cell in place of its text, such as a [Fluent2Badge]; return null for
  /// a cell with its text. A yes or no shows a check mark without it, or a
  /// checkbox where people can change it.
  final Widget? Function(BuildContext context, RawDataGridCell<R> cell)?
  cellBuilder;

  /// The height of the rows: 44, 34 or 24; on Windows 40, 32 or 24.
  final Fluent2TableSize size;

  /// The focus of the grid; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it comes, if nothing else has it.
  final bool autofocus;

  /// Its style, over [Fluent2ComponentThemes.dataGrid].
  ///
  /// `shape`, `corners` and `borderRadius` are for the whole grid, `padding` is
  /// that of a cell, of which only the sides count, and the height of
  /// `minimumSize` is that of a row. A sorted column and a selected row are
  /// `WidgetState.selected`. Uses only these, `backgroundColor`,
  /// `foregroundColor` and `textStyle`.
  final Fluent2Style? style;

  @override
  State<Fluent2TableView<R>> createState() => _Fluent2TableViewState<R>();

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
      ..add(
        ObjectFlagProperty<ValueChanged<RawTableLayout>>.has(
          'onLayoutChanged',
          onLayoutChanged,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<List<RawDataGridChange<R>>>>.has(
          'onRowsChanged',
          onRowsChanged,
        ),
      )
      ..add(
        ObjectFlagProperty<
          Widget? Function(BuildContext context, RawDataGridCell<R> cell)
        >.has('cellBuilder', cellBuilder),
      )
      ..add(
        EnumProperty<Fluent2TableSize>(
          'size',
          size,
          defaultValue: Fluent2TableSize.medium,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      );
  }
}

class _Fluent2TableViewState<R extends Object>
    extends State<Fluent2TableView<R>> {
  // One menu for the cells, and for the columns while [_choices] has some.
  final _menu = MenuController();
  final _area = GlobalKey();
  List<RawMenuEntry>? _choices;

  // What all cells share.
  late Fluent2ThemeData _theme;
  late _Colors _colors;
  late TextStyle _words, _strong;
  late EdgeInsets _sides;
  late bool _isLeft;
  late double _row, _head;
  // Whether a finger needs more room, and to see what it drags.
  late bool _finger;

  bool get _isSmallest => widget.size == Fluent2TableSize.extraSmall;

  Fluent2StyleOf _styleIn(Set<WidgetState> states) =>
      Fluent2StyleOf([widget.style, _theme.components.dataGrid], states);

  // The column of the check boxes.
  double get _boxes => _finger ? 48 : Fluent2Table.selectionWidth;

  // An arrow, and the space from it to the words; also each step of a tree, so
  // that an arrow is under the words above it.
  double get _arrowSize => _finger ? Fluent2IconSize.i20 : Fluent2IconSize.i12;
  double get _arrowRoom =>
      _arrowSize + (_finger ? _theme.spacing.m : _theme.spacing.s);

  double get _start => _isLeft ? _sides.left : _sides.right;
  double get _end => _isLeft ? _sides.right : _sides.left;

  // A cell's background with its lines, and a [frame] over them.
  Widget _ground({
    required Color fill,
    required Set<WidgetState> states,
    RawDataGridPin? pinned,
    Color? line,
    Color? end,
    Widget? frame,
    bool isFoot = false,
    AlignmentGeometry alignment = Alignment.center,
    EdgeInsetsGeometry? padding,
    Widget? child,
  }) {
    final c = _colors, isMoved = states.contains(WidgetState.dragged);
    BorderSide side(Color? color) =>
        color == null ? BorderSide.none : BorderSide(color: color);
    final moved = isMoved ? c.edge : null;
    final under = states.contains(WidgetState.scrolledUnder) && !isMoved
        ? c.edge
        : null;
    var content = child;
    if (padding != null) content = Padding(padding: padding, child: content);
    final box = DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        // Above the totals, over the line of the last row.
        boxShadow: isFoot
            ? [BoxShadow(color: c.line, offset: const Offset(0, -1))]
            : null,
        border: BorderDirectional(
          bottom: side(line),
          start: side(moved ?? (pinned == RawDataGridPin.end ? under : null)),
          end: side(
            moved ??
                (pinned == RawDataGridPin.start ? under : null) ??
                end ??
                c.columnLine,
          ),
        ),
      ),
      child: Align(alignment: alignment, child: content),
    );
    return frame == null
        ? box
        : Stack(
            fit: StackFit.passthrough,
            children: [
              box,
              Positioned.fill(child: IgnorePointer(child: frame)),
            ],
          );
  }

  // The ring round a cell with the focus, and round one whose value was refused.
  Widget? _frame(Set<WidgetState> states, {bool isWrong = false}) {
    final isFocused = states.contains(WidgetState.focused);
    if (!isWrong) return isFocused ? const Fluent2FocusRing() : null;
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: _theme.shapeScheme.corners
            .border(RawCorner.small)
            .copyWith(
              side: BorderSide(color: _colors.error, width: isFocused ? 2 : 1),
            ),
      ),
    );
  }

  AlignmentGeometry _sideOf(RawDataGridColumn<R> column) => column.numeric
      ? AlignmentDirectional.centerEnd
      : AlignmentDirectional.centerStart;

  Widget _heading(BuildContext context, RawDataGridHeading<R> heading) {
    final RawDataGridHeading(:column, :sort, :states) = heading;
    final c = _colors;
    final over = !states.contains(WidgetState.dragged) && column.sortable;
    final canSize = widget.onLayoutChanged != null && column.resizable;
    final words = _ink(c.headingWords, {
      ...states,
      if (sort != null) WidgetState.selected,
    });
    return _ground(
      fill: over && states.contains(WidgetState.pressed)
          ? c.headingPressed
          : over && states.contains(WidgetState.hovered)
          ? c.headingHovered
          : c.heading,
      states: states,
      pinned: column.pinned,
      line: _isSmallest ? null : c.line,
      // Where people drag the width.
      end: canSize && states.contains(WidgetState.hovered) ? c.edge : null,
      frame: _frame(states),
      alignment: column.selectsRows ? Alignment.center : _sideOf(column),
      padding: column.selectsRows ? null : _sides,
      child: column.selectsRows
          ? _selectAll(heading)
          : DefaultTextStyle(
              style: words,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: _theme.spacing.xs,
                children: [
                  // Numbers and their heading end in a line.
                  if (sort != null && column.numeric) _sortMark(sort, words),
                  Flexible(
                    child:
                        column.labelWidget ??
                        fluent2CapCentred(
                          Text(
                            column.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                  ),
                  if (sort != null && !column.numeric) _sortMark(sort, words),
                ],
              ),
            ),
    );
  }

  Widget _sortMark(RawSortDirection sort, TextStyle words) => Padding(
    padding: EdgeInsets.only(top: _theme.spacing.xxs),
    child: Icon(
      sort == RawSortDirection.ascending
          ? Fluent2Icons.arrowUp
          : Fluent2Icons.arrowDown,
      size: Fluent2IconSize.i12,
      color: words.color,
    ),
  );

  Widget? _selectAll(RawDataGridHeading<R> heading) =>
      switch (heading.selection) {
        null => null,
        final selection => _checkbox(
          value: switch (selection) {
            RawDataTableSelection.all => true,
            RawDataTableSelection.some => null,
            RawDataTableSelection.none => false,
          },
          semanticLabel: Fluent2Localizations.of(context).selectAllRows,
          onChanged: switch (heading.onSelectAll) {
            null => null,
            final select => (_) => select(),
          },
        ),
      };

  // A check box that takes no keyboard. It is in the middle of its own column, and
  // starts where the texts do in another.
  Widget _checkbox({
    required bool? value,
    required String semanticLabel,
    required ValueChanged<bool>? onChanged,
    bool selects = true,
  }) {
    // The room round its box is higher than the smallest rows.
    final box = OverflowBox(
      minHeight: 0,
      maxHeight: double.infinity,
      fit: OverflowBoxFit.deferToChild,
      child: ExcludeFocus(
        child: Fluent2Checkbox(
          value: value,
          semanticLabel: semanticLabel,
          onChanged: onChanged,
        ),
      ),
    );
    return selects
        ? box
        : Transform.translate(
            offset: Offset(_isLeft ? -_theme.spacing.s : _theme.spacing.s, 0),
            child: box,
          );
  }

  // [words] in the style's colour and type.
  TextStyle _ink(TextStyle words, Set<WidgetState> states) {
    final look = _styleIn(states);
    return words.copyWith(color: look.foregroundColor).merge(look.textStyle);
  }

  TextStyle _type(RawDataGridColumn<R> column, TextStyle style) =>
      column.numeric ? style.figuresIn(_theme) : style;

  // The background of a chosen cell.
  Color _chosen(Color under) => Color.alphaBlend(
    _colors.accent.withValues(alpha: _theme.isDark ? .24 : .1),
    under,
  );

  // The background of a row.
  Color _fill(Set<WidgetState> states, {bool isRowSelected = false}) {
    final c = _colors, over = states.contains(WidgetState.hovered);
    final own =
        _styleIn({
          if (over) WidgetState.hovered,
          if (isRowSelected) WidgetState.selected,
        }).backgroundColor ??
        // As Fluent has it, also a selected row is grey under the pointer.
        (isRowSelected
            ? (over ? c.selectedHovered : c.selected)
            : (over ? c.hovered : c.page));
    return states.contains(WidgetState.selected) &&
            !isRowSelected &&
            !states.contains(WidgetState.focused)
        ? _chosen(own)
        : own;
  }

  // The arrow that opens a group or a row of a tree, with the space before it. A
  // row that holds nothing keeps the space, so that all names stand in a line.
  // In a line that starts in the column of the check boxes ([underBoxes]), the
  // first arrow is under those and the names are under the texts.
  Widget _arrow({
    required int depth,
    required bool isOpen,
    required VoidCallback? onTap,
    bool underBoxes = false,
  }) {
    final words = _arrowRoom;
    // The space before the arrow, and what there is before the words.
    final (before, whole) = switch (depth) {
      _ when !underBoxes => (
        _start + words * depth,
        _start + words * (depth + 1),
      ),
      0 => ((_boxes - _arrowSize) / 2, _boxes + _start),
      _ => (
        _boxes + _start + words * (depth - 1),
        _boxes + _start + words * depth,
      ),
    };
    if (onTap == null) return SizedBox(width: whole);
    return _opens(
      onTap,
      Padding(
        padding: EdgeInsetsDirectional.only(
          start: before,
          end: math.max(0, whole - before - _arrowSize),
        ),
        child: Center(
          widthFactor: 1,
          child: AnimatedRotation(
            turns: isOpen ? (_isLeft ? .25 : -.25) : 0,
            duration: Fluent2Motion.of(context, _theme.motion.normal),
            curve: _theme.motion.easyEase,
            child: Icon(
              _finger ? Fluent2Icons.chevronRight : Fluent2Icons.chevronRight12,
              size: _arrowSize,
              color: _colors.quiet,
            ),
          ),
        ),
      ),
    );
  }

  // What opens and closes at a press, for a mouse or a finger. The grid has the
  // keys, and tells a screen reader.
  Widget _opens(VoidCallback onTap, Widget child) => MouseRegion(
    cursor: SystemMouseCursors.click,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: onTap,
      child: child,
    ),
  );

  Widget _cell(BuildContext context, RawDataGridCell<R> cell) {
    final RawDataGridCell(:column, :states, :text, :depth, :isRowSelected) =
        cell;
    final c = _colors, error = cell.errorText, align = _sideOf(column);
    final over = states.contains(WidgetState.hovered);
    final style = _ink(_type(column, _words), {
      if (over) WidgetState.hovered,
      if (isRowSelected) WidgetState.selected,
    });
    var child =
        widget.cellBuilder?.call(context, cell) ??
        switch (cell.value) {
          final bool yes when cell.onChanged != null => _checkbox(
            value: yes,
            semanticLabel: column.label.isEmpty
                ? Fluent2Localizations.of(context).selectRow(text)
                : column.label,
            onChanged: cell.onChanged,
            selects: column.selectsRows,
          ),
          true => Icon(
            Fluent2Icons.checkmark16,
            size: Fluent2IconSize.i16,
            color: style.color,
            semanticLabel: text,
          ),
          false => Semantics(label: text),
          _ => fluent2CapCentred(
            Text(
              text,
              style: style,
              textAlign: column.numeric ? TextAlign.end : null,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        };
    if (error != null) {
      // Also for those who don't see the red. Numbers still end in a line.
      child = Row(
        spacing: _theme.spacing.xs,
        children: [
          if (column.numeric) _alert(),
          Expanded(
            child: Align(alignment: align, heightFactor: 1, child: child),
          ),
          if (!column.numeric) _alert(),
        ],
      );
    }
    final box = _ground(
      fill: _fill(states, isRowSelected: isRowSelected),
      states: states,
      pinned: column.pinned,
      line: _isSmallest || isRowSelected && !over && c.columnLine == null
          ? null
          : c.line,
      frame: _frame(states, isWrong: error != null),
      alignment: column.selectsRows ? Alignment.center : align,
      padding: column.selectsRows
          ? null
          : depth == null
          ? _sides
          : EdgeInsetsDirectional.only(end: _end),
      child: depth == null
          ? child
          : Row(
              children: [
                _arrow(depth: depth, isOpen: cell.isOpen, onTap: cell.onToggle),
                Expanded(
                  child: Align(alignment: align, heightFactor: 1, child: child),
                ),
              ],
            ),
    );
    return error == null ? box : Fluent2Tooltip(message: error, child: box);
  }

  Widget _alert() => Icon(
    Fluent2Icons.errorCircleFilled,
    size: _isSmallest ? Fluent2IconSize.i12 : Fluent2IconSize.i16,
    color: _colors.error,
  );

  // A cell of a group's line, or of the line with the totals.
  Widget _summary(BuildContext context, RawDataGridSummary<R> summary) {
    final RawDataGridSummary(:column, :states, :label, :text) = summary;
    final words = RawWidgetsLocalizations.of(context),
        c = _colors,
        isFoot = summary.groupedBy == null;
    Widget line(String text, TextStyle style, {String? semanticsLabel}) =>
        fluent2CapCentred(
          Text(
            text,
            style: style,
            semanticsLabel: semanticsLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        );
    // A sum that is wider than its column is smaller, never cut.
    final total = text.isEmpty
        ? null
        : FittedBox(
            fit: BoxFit.scaleDown,
            child: line(text, _type(column, _strong)),
          );
    final name = label == null
        ? null
        : Row(
            children: [
              if (isFoot)
                // In a line with the names, not with the boxes before them.
                SizedBox(width: _start + (column.selectsRows ? _boxes : 0))
              else
                _arrow(
                  depth: summary.depth,
                  isOpen: summary.isOpen,
                  onTap: summary.onToggle,
                  underBoxes: column.selectsRows,
                ),
              Flexible(child: line(label, _strong)),
              if (!isFoot) ...[
                SizedBox(width: _theme.spacing.s),
                line(
                  words.formatDecimal(summary.rowCount),
                  _words.copyWith(color: c.quiet),
                  semanticsLabel: words.rowCountLabel(summary.rowCount),
                ),
              ],
              if (total != null) ...[
                SizedBox(width: _theme.spacing.s),
                const Spacer(),
                total,
              ],
            ],
          );
    final isChosen =
        states.contains(WidgetState.selected) &&
        !states.contains(WidgetState.focused);
    final own = isFoot
        ? c.foot
        : states.contains(WidgetState.hovered)
        ? c.hovered
        : c.group;
    final cell = _ground(
      fill: isChosen ? _chosen(own) : own,
      states: states,
      pinned: column.pinned,
      line: isFoot || _isSmallest ? null : c.line,
      frame: _frame(states),
      isFoot: isFoot,
      alignment: name != null ? Alignment.center : _sideOf(column),
      padding: name == null ? _sides : EdgeInsetsDirectional.only(end: _end),
      child: name ?? total,
    );
    return switch (summary.onToggle) {
      null => cell,
      final toggle => _opens(toggle, cell),
    };
  }

  // A cell whose row isn't there yet. The bar stands still: dozens of them that
  // move would draw all eyes.
  Widget _placeholder(
    BuildContext context,
    RawDataGridPlaceholder<R> placeholder,
  ) {
    final RawDataGridPlaceholder(:column, :states, :index) = placeholder;
    return _ground(
      fill: _fill(states),
      states: states,
      pinned: column.pinned,
      line: _isSmallest ? null : _colors.line,
      alignment: _sideOf(column),
      padding: _sides,
      child: !placeholder.isLate || column.selectsRows
          ? null
          : FractionallySizedBox(
              // Not all as long, as texts aren't.
              widthFactor: column.numeric ? .5 : const [.8, .6, .7][index % 3],
              child: SizedBox(
                height: MediaQuery.textScalerOf(context)
                    .scale(_words.fontSize!),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: _theme.colors.neutralStencil1,
                    borderRadius: BorderRadius.circular(_theme.radiusMedium),
                  ),
                ),
              ),
            ),
    );
  }

  // In place of the first row that couldn't be loaded, and as high.
  Widget _failure(BuildContext context, Object _, VoidCallback retry) {
    final words = RawWidgetsLocalizations.of(context), s = _theme.spacing;
    return Container(
      constraints: BoxConstraints(minHeight: _row),
      decoration: BoxDecoration(
        color: _fill(const {}),
        border: Border(bottom: BorderSide(color: _colors.line)),
      ),
      padding: _sides,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: Wrap(
          spacing: s.s,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: s.s,
              children: [
                _alert(),
                Flexible(child: Text(words.searchFailedMessage, style: _words)),
              ],
            ),
            Fluent2Button(
              onPressed: retry,
              size: Fluent2ButtonSize.small,
              child: Text(words.retryButtonLabel),
            ),
          ],
        ),
      ),
    );
  }

  // The words stand where they do in the cell. Several lines and what is wrong go
  // over the rows below.
  Widget _editor(BuildContext context, RawDataGridEditor<R> editor) {
    final error = editor.errorText, column = editor.column, s = _theme.spacing;
    const line = Fluent2ChromeMetrics.hairline;
    return ColoredBox(
      color: _colors.page,
      child: Fluent2FieldFrame(
        appearance: Fluent2InputAppearance.outline,
        focused: true,
        enabled: true,
        invalid: error != null,
        minHeight: 0,
        touchTarget: false,
        padding: _sides.copyWith(
          left: math.max(0, _sides.left - line),
          right: math.max(0, _sides.right - line),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: _row - 2 * line),
              child: Center(
                heightFactor: 1,
                child: DefaultTextStyle.merge(
                  style: _type(column, _words),
                  child: fluent2CapCentred(editor.field),
                ),
              ),
            ),
            if (error != null)
              Padding(
                padding: EdgeInsets.only(bottom: s.s),
                child: Row(
                  mainAxisAlignment: column.numeric
                      ? MainAxisAlignment.end
                      : MainAxisAlignment.start,
                  spacing: s.xs,
                  children: [
                    Icon(
                      Fluent2Icons.errorCircleFilled,
                      size: Fluent2IconSize.i12,
                      color: _colors.error,
                    ),
                    Flexible(
                      child: Text(
                        error,
                        style: _theme.caption1.c(_colors.error),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  // The message of this grid that came last. The next takes its place.
  Fluent2Raised? _said;

  Fluent2Raised _message(
    String words,
    Fluent2ToastIntent tone, {
    String? action,
    VoidCallback? onAction,
    Duration? duration,
  }) {
    _said?.dismiss();
    return _said = showFluent2Toast(
      context,
      words,
      tone: tone,
      actionLabel: action,
      onAction: onAction,
      duration: duration,
    );
  }

  // Unless there is another by now.
  void _takeAway(Fluent2Raised? message) {
    if (message != null && identical(message, _said)) message.dismiss();
  }

  // Says that changes weren't saved: by now people may be elsewhere.
  void _refused(List<RawDataGridRefusal<R>> refusals) {
    final words = RawWidgetsLocalizations.of(context), first = refusals.first;
    final isLost = first.error != null;
    final message = _message(
      [
        words.saveFailedMessage,
        if (refusals.length > 1)
          words.rowCountLabel(refusals.length)
        else if (!isLost)
          first.errorText,
      ].join(': '),
      Fluent2ToastIntent.error,
      action: isLost
          ? words.retryButtonLabel
          : first.edit == null
          ? null
          : words.editButtonLabel,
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
        : _message(
            [words.loadingLabel, ?rows].join(': '),
            Fluent2ToastIntent.info,
            duration: const Duration(days: 1),
          );
    final went = await fetch.result;
    if (!mounted) return;
    switch (went) {
      case RawDataGridFetchResult.done when fetch.copies:
        _message(words.copiedLabel, Fluent2ToastIntent.success);
      case RawDataGridFetchResult.done || RawDataGridFetchResult.cancelled:
        _takeAway(busy);
      case RawDataGridFetchResult.late:
        // The press on the button is what the browser asks for.
        _message(
          rows ?? words.loadingLabel,
          Fluent2ToastIntent.info,
          action: words.copyButtonLabel,
          onAction: fetch.again,
        );
      case RawDataGridFetchResult.failed:
        _message(
          words.searchFailedMessage,
          Fluent2ToastIntent.error,
          action: words.retryButtonLabel,
          onAction: fetch.again,
        );
      case RawDataGridFetchResult.tooMany:
        _message(
          words.rowLimitLabel(RawDataGridFetch.rowLimit),
          Fluent2ToastIntent.warning,
        );
    }
  }

  // Hides the column whose heading was pressed, and shows and hides all others.
  void _chooseColumns(BuildContext heading, String id) {
    final words = RawWidgetsLocalizations.of(heading),
        choices = RawTableColumns.choicesOf(heading);
    String nameOf(RawTableColumnChoice choice) =>
        choice.column.label ?? choice.column.id;
    final items = [
      for (final choice in choices)
        if (choice.column.id == id && choice.onPressed != null) ...[
          RawMenuEntry(
            label: words.tableMenuHideLabel(nameOf(choice)),
            onPressed: choice.onPressed,
          ),
          const RawMenuEntry.divider(),
        ],
      for (final choice in choices)
        RawMenuEntry(
          label: nameOf(choice),
          checked: choice.shown,
          onPressed: choice.onPressed,
        ),
      const RawMenuEntry.divider(),
      RawMenuEntry(
        label: words.tableMenuShowAllLabel,
        onPressed: RawTableColumns.showAllOf(heading),
      ),
    ];
    final box = heading.findRenderObject()! as RenderBox,
        area = _area.currentContext!.findRenderObject()! as RenderBox;
    setState(() => _choices = items);
    _menu.open(
      position: area.globalToLocal(
        box.localToGlobal(
          Offset(_isLeft ? 0 : box.size.width, box.size.height),
        ),
      ),
    );
  }

  List<RawMenuEntry> _cellItems(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context),
        controller = widget.controller;
    final apple = switch (defaultTargetPlatform) {
      TargetPlatform.macOS || TargetPlatform.iOS => true,
      _ => false,
    };
    String? keys(LogicalKeyboardKey key, {bool alone = false}) => _finger
        ? null
        : rawShortcutLabel(
            context,
            SingleActivator(
              key,
              meta: apple && !alone,
              control: !apple && !alone,
            ),
          );
    return [
      if (_canChange)
        RawMenuEntry(
          label: words.cutButtonLabel,
          shortcut: keys(LogicalKeyboardKey.keyX),
          onPressed: () => unawaited(controller.cut()),
        ),
      RawMenuEntry(
        label: words.copyButtonLabel,
        shortcut: keys(LogicalKeyboardKey.keyC),
        onPressed: () => unawaited(controller.copy()),
      ),
      if (_canChange) ...[
        RawMenuEntry(
          label: words.pasteButtonLabel,
          shortcut: keys(LogicalKeyboardKey.keyV),
          onPressed: () => unawaited(controller.paste()),
        ),
        const RawMenuEntry.divider(),
        RawMenuEntry(
          label: words.clearButtonTooltip,
          shortcut: keys(LogicalKeyboardKey.delete, alone: true),
          onPressed: controller.clear,
        ),
      ],
    ];
  }

  bool get _canChange =>
      widget.onRowsChanged != null || widget.controller.savesChanges;

  // The menu of the cells, and that of the columns.
  Widget _withMenu(BuildContext context, Widget child) {
    final items = _choices ?? _cellItems(context), label = widget.semanticLabel;
    final rows = Fluent2MenuRows(items);
    return Listener(
      onPointerDown: (event) {
        // From the menu of the columns right to that of a cell.
        if (_menu.isOpen && event.buttons == kSecondaryButton) {
          setState(() => _choices = null);
        }
      },
      child: RawContextMenu(
        controller: _menu,
        menuChildren: items,
        semanticLabel: _choices == null
            ? label
            : RawWidgetsLocalizations.of(context).tableMenuLabel,
        regionLabel: label,
        onOpenChangeRequested: (request) {
          if (request.open) setState(() => _choices = null);
          return true;
        },
        itemBuilder: rows.row,
        dividerBuilder: rows.line,
        surfaceBuilder: rows.panel,
        submenuDelay: rows.submenuDelay(context),
        child: child,
      ),
    );
  }

  // The end of a heading, which people drag.
  Widget _edge(BuildContext context, Set<WidgetState> states) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: states.contains(WidgetState.dragged)
        ? Container(width: 2, color: _colors.accent)
        : _finger
        ? Container(
            width: 3,
            height: 16,
            margin: const EdgeInsetsDirectional.only(end: 1),
            decoration: ShapeDecoration(
              shape: const StadiumBorder(),
              color: _colors.edge,
            ),
          )
        : null,
  );

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller,
        words = RawWidgetsLocalizations.of(context);
    final t = _theme = context.fluent2Theme;
    final c = _colors = _Colors(t, small: _isSmallest);
    final own = _styleIn(const {}), direction = Directionality.of(context);
    final onWindows = fluent2OnWindows(t);
    _isLeft = direction == TextDirection.ltr;
    _words = _ink(c.words, const {});
    _strong = _words.strong;
    _sides =
        (own.padding(direction) ??
                EdgeInsets.symmetric(
                  horizontal: onWindows ? t.spacing.m : t.spacing.s,
                ))
            .copyWith(top: 0, bottom: 0);
    final targets = RawTapTargets.of(context);
    _finger = targets.inputOn() == RawInput.touch;
    // What the text needs more at the size the user has set.
    final line = _words.fontSize! * (_words.height ?? 1.2),
        grown = math.max(
          0.0,
          MediaQuery.textScalerOf(context).scale(line) - line,
        );
    double high(double own) => math.max(
      (own + grown).roundToDouble(),
      _finger ? targets.sizeOn().height : 0,
    );
    _row = high(
      own.minimumSize?.height ??
          switch (widget.size) {
            Fluent2TableSize.extraSmall => 24,
            Fluent2TableSize.small => onWindows ? 32 : 34,
            Fluent2TableSize.medium => onWindows ? 40 : 44,
          },
    );
    _head = high(_finger ? 40 : 32);
    final grid = RawDataGrid<R>(
      key: _area,
      controller: controller,
      semanticLabel: widget.semanticLabel,
      rowExtent: _row,
      headingExtent: _head,
      selectionExtent: _boxes,
      layout: widget.layout,
      onLayoutChanged: widget.onLayoutChanged,
      onChooseColumns: _chooseColumns,
      motion: RawMotion.timed(
        duration: t.motion.normal,
        curve: t.motion.decelerateMid,
      ),
      edgeExtent: _finger ? 24 : 8,
      edgeBuilder: _edge,
      headingBuilder: _heading,
      cellBuilder: _cell,
      summaryBuilder: _summary,
      placeholderBuilder: _placeholder,
      failureBuilder: _failure,
      rangeBuilder: (context, states) => ValueListenableBuilder(
        valueListenable: controller.range,
        builder: (context, range, _) {
          final isFocused = states.contains(WidgetState.focused);
          // One cell alone has its own ring.
          return isFocused && range?.cellCount == 1
              ? const SizedBox.shrink()
              : DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(color: isFocused ? c.accent : c.quiet),
                  ),
                );
        },
      ),
      handleBuilder: (context) => Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: c.accent,
          border: Border.all(color: c.page, width: 2),
        ),
      ),
      onRowsChanged: widget.onRowsChanged,
      onLeftOut: (count) =>
          _message(words.valuesLeftOutLabel(count), Fluent2ToastIntent.warning),
      onFetch: (fetch) => unawaited(_fetching(fetch)),
      onRefused: _refused,
      editorBuilder: _editor,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
    );
    final shape =
        (own.outline(t, RawCorner.small) ??
                t.shapeScheme.corners.border(RawCorner.small))
            .copyWith(
              side:
                  c.outline == null && own.side == null && own.sideColor == null
                  ? BorderSide.none
                  : fluent2Border(t, own, c.outline ?? c.line),
            );
    return DecoratedBox(
      decoration: ShapeDecoration(color: _fill(const {}), shape: shape),
      child: Padding(
        padding: shape.dimensions,
        child: ClipPath(
          clipper: ShapeBorderClipper(
            shape: shape.copyWith(side: BorderSide.none),
            textDirection: direction,
          ),
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              _withMenu(context, grid),
              Positioned.fill(
                top: _head,
                child: ListenableBuilder(
                  listenable: controller,
                  builder: (context, _) => controller.rowCount > 0
                      ? const SizedBox.shrink()
                      : ColoredBox(
                          color: _fill(const {}),
                          child: Center(
                            child: Padding(
                              padding: EdgeInsets.all(t.spacing.l),
                              child: Text(
                                controller.rows.isEmpty
                                    ? words.noDataLabel
                                    : words.noResultsLabel,
                                textAlign: TextAlign.center,
                                style: _words.copyWith(color: c.quiet),
                              ),
                            ),
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// The colours and the type of a grid: those of Fluent's DataGrid on the web, and
// WinUI's in the Windows version. No background is transparent, as rows go under
// the pinned columns.
class _Colors {
  factory _Colors(Fluent2ThemeData t, {required bool small}) {
    final c = t.colors, type = small ? t.caption1 : t.body1;
    if (!fluent2OnWindows(t)) {
      final page = c.neutralBackground1;
      Color step(Color token) =>
          Color.alphaBlend(fluent2SubtleStep(t, token), page);
      final words = type.c(c.neutralForeground1);
      return _Colors._(
        page: page,
        hovered: step(c.subtleBackgroundHover),
        selected: Color.alphaBlend(fluent2BrandWell(t), page),
        selectedHovered: step(c.subtleBackgroundHover),
        heading: page,
        headingHovered: step(c.subtleBackgroundHover),
        headingPressed: step(c.subtleBackgroundPressed),
        group: page,
        foot: c.neutralBackground2,
        line: c.neutralStroke2,
        edge: c.neutralStroke1,
        accent: c.compoundBrandStroke,
        quiet: c.neutralForeground3,
        error: t.sharedColors.paletteRedForeground1,
        words: words,
        headingWords: words,
      );
    }
    final w = Fluent2WinColors.of(t);
    final page = Color.alphaBlend(
      w.cardBackgroundFillColorDefault,
      w.solidBackgroundFillColorBase,
    );
    final second = Color.alphaBlend(w.subtleFillColorSecondary, page),
        third = Color.alphaBlend(w.subtleFillColorTertiary, page),
        words = type.c(w.textFillColorPrimary);
    return _Colors._(
      page: page,
      hovered: second,
      selected: second,
      selectedHovered: third,
      heading: second,
      headingHovered: third,
      headingPressed: third,
      group: Color.alphaBlend(
        w.cardBackgroundFillColorSecondary,
        w.solidBackgroundFillColorBase,
      ),
      foot: second,
      line: w.cardStrokeColorDefault,
      columnLine: w.cardStrokeColorDefault,
      outline: w.cardStrokeColorDefault,
      edge: w.controlStrongStrokeColorDefault,
      accent: Fluent2WinAccent.of(t).fill,
      quiet: w.textFillColorSecondary,
      error: w.systemFillColorCritical,
      words: words,
      headingWords: words.strong,
    );
  }

  const _Colors._({
    required this.page,
    required this.hovered,
    required this.selected,
    required this.selectedHovered,
    required this.heading,
    required this.headingHovered,
    required this.headingPressed,
    required this.group,
    required this.foot,
    required this.line,
    required this.edge,
    required this.accent,
    required this.quiet,
    required this.error,
    required this.words,
    required this.headingWords,
    this.columnLine,
    this.outline,
  });

  // The backgrounds.
  final Color page, hovered, selected, selectedHovered, group, foot;
  final Color heading, headingHovered, headingPressed;

  // The lines under the rows, after the columns and round it all, and that beside
  // pinned columns and where people drag.
  final Color line, edge;
  final Color? columnLine, outline;

  // Of chosen cells, of quiet words and of what is wrong.
  final Color accent, quiet, error;

  final TextStyle words, headingWords;
}
