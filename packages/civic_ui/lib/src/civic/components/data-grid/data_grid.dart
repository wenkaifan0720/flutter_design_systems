import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../knobs.dart' show civicSpringOf;
import '../../parts/glyph_slot.dart';
import '../../parts/menu_row.dart';
import '../../parts/paint.dart';
import '../../parts/style_slots.dart';
import '../../parts/triangle.dart';
import '../../parts/underline.dart';
import '../../theme.dart';
import '../checkbox/checkbox.dart';
import '../link/link.dart';
import '../menu/menu.dart';
import '../skeleton/skeleton.dart';
import '../toast/toast.dart';
import '../tooltip/tooltip.dart';

/// A table of thousands of rows that scrolls down under its headings and
/// sideways. For some dozens of rows use a [CivicTable].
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
/// CivicDataGrid<({String permit, double fee})>(
///   controller: permits,
///   semanticLabel: 'Permits',
/// )
/// ```
///
/// {@category Lists and data}
class CivicDataGrid<R extends Object> extends StatefulWidget {
  /// A grid of the rows in [controller].
  const CivicDataGrid({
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

  /// Builds a cell in place of its text, such as a [CivicTag]; return null for
  /// a cell with its text. A yes or no shows a check mark without it, or a
  /// checkbox where people can change it.
  final Widget? Function(BuildContext context, RawDataGridCell<R> cell)?
  cellBuilder;

  /// The focus of the grid; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it comes, if nothing else has it.
  final bool autofocus;

  /// Its style, over [CivicThemeData.tableStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `padding` (its sides),
  /// `textStyle`, `iconSize`, `side`, `sideColor`, `minimumSize`, `maximumSize`
  /// and `fixedSize`.
  final CivicStyle? style;

  @override
  State<CivicDataGrid<R>> createState() => _CivicDataGridState<R>();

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
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

class _CivicDataGridState<R extends Object> extends State<CivicDataGrid<R>> {
  late CivicThemeData _theme;
  late RawStyleOf _style;
  late TextStyle _words;
  late TextStyle _strong;
  late EdgeInsets _sides;
  late BorderSide _line;
  late bool _isLeft;
  late double _row;
  // Whether a finger needs more room, and to see what it drags.
  late bool _finger;

  // How much further in each level of a tree and of groups is.
  static const double _indent = CivicSpacing.s24;

  double get _boxes => _finger ? 56 : 48;

  double get _start => _isLeft ? _sides.left : _sides.right;
  double get _end => _isLeft ? _sides.right : _sides.left;

  Color get _page => _style.backgroundColor ?? _theme.background;

  Color get _ink => _style.foregroundColor ?? _theme.textPrimary;

  // The heavy line under the headings and above the totals.
  BorderSide get _rule =>
      _style.side ?? BorderSide(color: _theme.border, width: CivicMetrics.edge);

  // A cell's background with its lines. One with the focus is the yellow plate
  // with its bar. One with something wrong has the red line at its start.
  Widget _ground({
    required Color fill,
    required Set<WidgetState> states,
    RawDataGridPin? pinned,
    BorderSide line = BorderSide.none,
    BorderSide end = BorderSide.none,
    bool isWrong = false,
    bool isFoot = false,
    AlignmentGeometry alignment = Alignment.center,
    EdgeInsetsGeometry padding = EdgeInsets.zero,
    Widget? child,
  }) {
    final t = _theme;
    final isMoved = states.contains(WidgetState.dragged),
        isFocused = states.contains(WidgetState.focused);
    final moved = BorderSide(color: t.action, width: CivicMetrics.edge),
        wrong = BorderSide(color: t.danger, width: CivicMetrics.edge);
    final under = states.contains(WidgetState.scrolledUnder)
        ? BorderSide(color: t.border)
        : BorderSide.none;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isFocused ? t.focus : fill,
        // Above the totals, over the line of the last row.
        boxShadow: isFoot
            ? [BoxShadow(color: _rule.color, offset: Offset(0, -_rule.width))]
            : null,
        border: BorderDirectional(
          top: isWrong ? wrong : BorderSide.none,
          bottom: isFocused
              ? BorderSide(color: t.focusBar, width: CivicMetrics.bar)
              : isWrong
              ? wrong
              : line,
          start: isMoved
              ? moved
              : isWrong
              ? wrong.copyWith(width: CivicMetrics.insetRule)
              : pinned == RawDataGridPin.end
              ? under
              : BorderSide.none,
          end: isMoved
              ? moved
              : isWrong
              ? wrong
              : pinned == RawDataGridPin.start && end == BorderSide.none
              ? under
              : end,
        ),
      ),
      child: Padding(
        padding: padding,
        child: Align(alignment: alignment, child: child),
      ),
    );
  }

  AlignmentGeometry _sideOf(RawDataGridColumn<R> column) => column.numeric
      ? AlignmentDirectional.centerEnd
      : AlignmentDirectional.centerStart;

  TextStyle _type(RawDataGridColumn<R> column, TextStyle style) =>
      column.numeric
      ? style.copyWith(fontFeatures: const [FontFeature.tabularFigures()])
      : style;

  Widget _said(String text, TextStyle style, {String? semanticsLabel}) => Text(
    text,
    style: style,
    semanticsLabel: semanticsLabel,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
  );

  Widget _heading(BuildContext context, RawDataGridHeading<R> heading) {
    final RawDataGridHeading(:column, :sort, :states) = heading;
    final t = _theme;
    final isOver =
        !states.contains(WidgetState.dragged) &&
        (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed));
    final isFocused = states.contains(WidgetState.focused);
    final ink = isFocused
        ? t.onFocus
        : !column.sortable
        ? _ink
        : isOver
        ? Color.lerp(t.action, t.textPrimary, .45)!
        : t.action;
    final style = _strong.copyWith(color: ink);
    final label = column.labelWidget ?? _said(column.label, const TextStyle());
    final arrow = sort == null
        ? null
        : CivicGlyph(
            sort == RawSortDirection.ascending
                ? RawGlyph.sortAscending
                : RawGlyph.sortDescending,
            size: _style.iconSize ?? 18,
            applyTextScaling: true,
            color: ink,
          );
    return _ground(
      fill: isOver || states.contains(WidgetState.dragged) ? t.surface : _page,
      states: states,
      pinned: column.pinned,
      line: _rule,
      // Where people can drag it.
      end:
          isOver &&
              !_finger &&
              widget.onLayoutChanged != null &&
              column.resizable
          ? BorderSide(color: t.border)
          : BorderSide.none,
      alignment: column.selectsRows ? Alignment.center : _sideOf(column),
      padding: column.selectsRows ? EdgeInsets.zero : _sides,
      child: column.selectsRows
          ? _selectAll(heading)
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: CivicSpacing.s4,
              children: [
                Flexible(
                  // What sorts is a link, as in a [CivicTable].
                  child: !column.sortable
                      ? DefaultTextStyle.merge(style: style, child: label)
                      : CivicUnderlined(
                          style: style.copyWith(
                            // The bar is the one line of what has the focus.
                            decoration: isFocused
                                ? TextDecoration.none
                                : TextDecoration.underline,
                            decorationColor: t.underline.colorAt(
                              ink,
                              isOver ? 1 : 0,
                            ),
                            decorationThickness: t.underline.thicknessAt(
                              isOver ? 1 : 0,
                            ),
                            decorationStyle: t.underline.style,
                          ),
                          child: label,
                        ),
                ),
                ?arrow,
              ],
            ),
    );
  }

  Widget? _selectAll(RawDataGridHeading<R> heading) =>
      switch (heading.selection) {
        null => null,
        final selection => _box(
          value: switch (selection) {
            RawDataTableSelection.all => true,
            RawDataTableSelection.some => null,
            RawDataTableSelection.none => false,
          },
          onChanged: switch (heading.onSelectAll) {
            null => null,
            final select => (_) => select(),
          },
        ),
      };

  // A checkbox that takes no keyboard, with room round it for a finger. One that
  // selects rows is in the middle of its column, any other under its heading.
  Widget _box({
    required bool? value,
    required ValueChanged<bool?>? onChanged,
    String? semanticLabel,
    bool selects = true,
  }) {
    final room = _finger ? CivicSpacing.s12 : 0.0;
    final box = CivicCheckbox(
      value: value,
      tristate: value == null,
      onChanged: onChanged,
      style: CivicStyle(
        padding: WidgetStatePropertyAll(
          selects
              ? EdgeInsets.symmetric(horizontal: room)
              : EdgeInsetsDirectional.only(end: room * 2),
        ),
      ),
    );
    return ExcludeFocus(
      child: semanticLabel == null
          ? box
          : Semantics(label: semanticLabel, child: box),
    );
  }

  Color _fill(Set<WidgetState> states, {bool isRowSelected = false}) {
    final t = _theme, over = states.contains(WidgetState.hovered);
    return isRowSelected || states.contains(WidgetState.selected)
        ? (over
              ? Color.lerp(t.secondaryFill, t.secondaryEdge, .4)!
              : t.secondaryFill)
        : over
        ? t.surface
        : _page;
  }

  // The triangle that opens a group or a row of a tree, with the space before it. A
  // row that holds nothing keeps the space, so that all names stand in a line.
  Widget _opener({
    required int depth,
    required bool isOpen,
    required bool isFocused,
    required VoidCallback? onTap,
  }) {
    final before = _start + _indent * depth,
        after = _finger ? CivicSpacing.s16 : CivicSpacing.s12;
    if (onTap == null) {
      return SizedBox(
        width:
            before +
            MediaQuery.textScalerOf(context).scale(CivicTriangle.size) +
            after,
      );
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsetsDirectional.only(start: before, end: after),
        child: Center(
          widthFactor: 1,
          child: CivicTriangle(
            isOpen: isOpen,
            color: isFocused ? _theme.onFocus : _theme.action,
          ),
        ),
      ),
    );
  }

  Widget _cell(BuildContext context, RawDataGridCell<R> cell) {
    final RawDataGridCell(:column, :states, :text, :depth) = cell;
    final t = _theme, error = cell.errorText;
    final isFocused = states.contains(WidgetState.focused);
    final ink = isFocused
        ? t.onFocus
        : error != null
        ? t.danger
        : _ink;
    // What is wrong is bold too, for those who don't see the red.
    final style = _type(
      column,
      (error == null ? _words : _strong).copyWith(color: ink),
    );
    final own = widget.cellBuilder?.call(context, cell);
    final child = own != null
        ? DefaultTextStyle.merge(
            style: style,
            child: IconTheme.merge(
              data: IconThemeData(color: ink),
              child: own,
            ),
          )
        : switch (cell.value) {
            final bool yes when cell.onChanged != null => _box(
              value: yes,
              semanticLabel: column.label,
              onChanged: (value) => cell.onChanged!(value!),
              selects: column.selectsRows,
            ),
            true => Semantics(
              label: text,
              child: CivicGlyph(RawGlyph.check, size: 24, color: ink),
            ),
            false => Semantics(label: text),
            _ => _said(text, style),
          };
    final align = column.selectsRows ? Alignment.center : _sideOf(column);
    final box = _ground(
      fill: _fill(states, isRowSelected: cell.isRowSelected),
      states: states,
      pinned: column.pinned,
      line: _line,
      isWrong: error != null,
      alignment: align,
      padding: column.selectsRows
          ? EdgeInsets.zero
          : depth == null
          ? _sides
          : EdgeInsetsDirectional.only(end: _end),
      child: depth == null
          ? child
          : Row(
              children: [
                _opener(
                  depth: depth,
                  isOpen: cell.isOpen,
                  isFocused: isFocused,
                  onTap: cell.onToggle,
                ),
                Expanded(
                  child: Align(alignment: align, heightFactor: 1, child: child),
                ),
              ],
            ),
    );
    return error == null ? box : CivicTooltip(message: error, child: box);
  }

  // A cell of a group's line, or of the line with the totals.
  Widget _summary(BuildContext context, RawDataGridSummary<R> summary) {
    final RawDataGridSummary(:column, :states, :label, :text) = summary;
    final t = _theme, words = RawWidgetsLocalizations.of(context);
    final isFoot = summary.groupedBy == null,
        isFocused = states.contains(WidgetState.focused);
    final ink = isFocused ? t.onFocus : _ink;
    final strong = _strong.copyWith(color: ink);
    // A sum that is wider than its column is smaller, never cut.
    final total = text.isEmpty
        ? null
        : FittedBox(
            fit: BoxFit.scaleDown,
            child: _said(text, _type(column, strong)),
          );
    final name = label == null
        ? null
        : Row(
            spacing: CivicSpacing.s8,
            children: [
              Flexible(
                child: Row(
                  children: [
                    if (isFoot)
                      // In a line with the names, not with the boxes before them.
                      SizedBox(
                        width: _start + (column.selectsRows ? _boxes : 0),
                      )
                    else
                      _opener(
                        depth: summary.depth,
                        isOpen: summary.isOpen,
                        isFocused: isFocused,
                        onTap: summary.onToggle,
                      ),
                    Flexible(child: _said(label, strong)),
                  ],
                ),
              ),
              if (!isFoot)
                _said(
                  words.formatDecimal(summary.rowCount),
                  _words.copyWith(color: isFocused ? ink : t.textSecondary),
                  semanticsLabel: words.rowCountLabel(summary.rowCount),
                ),
              if (total != null) ...[const Spacer(), total],
            ],
          );
    final cell = _ground(
      fill: states.contains(WidgetState.selected)
          ? _fill(states)
          : isFoot
          ? _page
          : states.contains(WidgetState.hovered)
          ? Color.lerp(t.surface, civicRowWash(t), .5)!
          : t.surface,
      states: states,
      pinned: column.pinned,
      line: isFoot ? BorderSide.none : _line,
      isFoot: isFoot,
      alignment: name != null ? Alignment.center : _sideOf(column),
      padding: name == null ? _sides : EdgeInsetsDirectional.only(end: _end),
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

  // A cell whose row isn't there yet. The bar stands still: dozens of them that
  // pulsed would draw all eyes.
  Widget _placeholder(
    BuildContext context,
    RawDataGridPlaceholder<R> placeholder,
  ) {
    final RawDataGridPlaceholder(:column, :states, :index) = placeholder;
    return _ground(
      fill: _fill(states),
      states: states,
      pinned: column.pinned,
      line: _line,
      alignment: _sideOf(column),
      padding: _sides,
      child: !placeholder.isLate || column.selectsRows
          ? null
          : FractionallySizedBox(
              // As words are: not all as long.
              widthFactor: column.numeric
                  ? .4
                  : .4 + (index * 7 + column.label.hashCode) % 6 / 10,
              child: CivicSkeletonBlock(
                height:
                    MediaQuery.textScalerOf(context).scale(_words.fontSize!) *
                    .7,
              ),
            ),
    );
  }

  // In place of the first row that couldn't be loaded, and as high.
  Widget _failure(BuildContext context, Object _, VoidCallback retry) {
    final words = RawWidgetsLocalizations.of(context);
    return Container(
      constraints: BoxConstraints(minHeight: _row),
      decoration: BoxDecoration(
        color: _page,
        border: Border(bottom: _line),
      ),
      padding: _sides + const EdgeInsets.symmetric(vertical: CivicSpacing.s4),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: Text.rich(
          TextSpan(
            children: [
              WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: Text(
                  words.searchFailedMessage,
                  style: _strong.copyWith(color: _theme.danger),
                ),
              ),
              const WidgetSpan(child: SizedBox(width: CivicSpacing.s16)),
              WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: CivicLink(
                  onPressed: retry,
                  textStyle: _words.copyWith(color: _theme.action),
                  child: Text(words.retryButtonLabel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // A field of Civic's in the cell: its dark border inside the yellow one. The
  // words stand where they do in the cell. Several lines and what is wrong go over
  // the rows below.
  Widget _editor(BuildContext context, RawDataGridEditor<R> editor) {
    final t = _theme, error = editor.errorText, column = editor.column;
    const ring = 3.0;
    return Container(
      decoration: BoxDecoration(
        color: _page,
        border: Border.all(color: t.focus, width: ring),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(
            color: error == null ? t.border : t.danger,
            width: CivicMetrics.edge,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.only(
            left: math.max(0, _sides.left - ring),
            right: math.max(0, _sides.right - ring),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(minHeight: _row - 2 * ring),
                child: Align(
                  heightFactor: 1,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: CivicSpacing.s4,
                    ),
                    child: DefaultTextStyle.merge(
                      style: _type(column, _words.copyWith(color: _ink)),
                      child: editor.field,
                    ),
                  ),
                ),
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: CivicSpacing.s8),
                  child: Text(
                    error,
                    textAlign: column.numeric ? TextAlign.end : null,
                    style: _strong.copyWith(color: t.danger),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _say(RawDataGridMessage message) {
    if (RawToaster.maybeOf(context) == null) return;
    final shown = CivicToast.show(
      context,
      message.text,
      actionLabel: message.actionLabel,
      onActionPressed: message.onAction,
      duration: message.kind == RawDataGridMessageKind.loading
          ? const Duration(seconds: 30)
          : null,
    );
    unawaited(
      message.done?.then((_) {
        // Unless there is another by now.
        if (shown != null && !shown.isReplaced) shown.dismiss();
      }),
    );
  }

  // The end of a heading, which people drag.
  Widget _edge(BuildContext context, Set<WidgetState> states) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: states.contains(WidgetState.dragged)
        ? Container(width: CivicMetrics.bar, color: _theme.action)
        : _finger
        ? Container(
            width: CivicMetrics.edge,
            height: 20,
            margin: const EdgeInsetsDirectional.only(end: CivicSpacing.s4),
            color: _theme.textSecondary,
          )
        : null,
  );

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final t = _theme = context.civicTheme, text = context.civicText;
    _style = RawStyleOf([widget.style, t.tableStyle], const {});
    _isLeft = Directionality.of(context) == TextDirection.ltr;
    _line = BorderSide(
      color: _style.sideColor ?? _style.side?.color ?? t.rule,
      width: _style.side?.width ?? 1,
    );
    // Many columns on a phone: the smaller text.
    final size = MediaQuery.sizeOf(context).width < CivicLayout.medium
        ? text.bodySmall.fontSize
        : null;
    _words = text.body.copyWith(fontSize: size).merge(_style.textStyle);
    _strong = text.label.copyWith(fontSize: size).merge(_style.textStyle);
    final room = _style.padding(Directionality.of(context));
    _sides = EdgeInsets.only(
      left: room?.left ?? CivicSpacing.s12,
      right: room?.right ?? CivicSpacing.s12,
    );
    final targets = RawTapTargets.of(context);
    _finger = targets.inputOn() == RawInput.touch;
    final line =
        MediaQuery.textScalerOf(context).scale(_words.fontSize!) *
        (_words.height ?? 1.45);
    _row = math
        .max(
          math.max(t.density.height(CivicMetrics.controlHeight), line + 16),
          targets.sizeOn().height,
        )
        .roundToDouble();
    final spring = civicSpringOf(t.motion.state);
    Widget grid(
      BuildContext context,
      void Function(BuildContext heading, String id)? chooseColumns,
    ) => RawDataGrid<R>(
      controller: controller,
      semanticLabel: widget.semanticLabel,
      rowExtent: _row,
      layout: widget.layout,
      onLayoutChanged: widget.onLayoutChanged,
      onChooseColumns: chooseColumns,
      motion: t.motion.panel,
      selectionExtent: _boxes,
      edgeExtent: _finger ? 24 : 8,
      edgeBuilder: _edge,
      headingBuilder: _heading,
      cellBuilder: _cell,
      summaryBuilder: _summary,
      placeholderBuilder: _placeholder,
      failureBuilder: _failure,
      emptyBuilder: (context, text) => Align(
        alignment: Alignment.topCenter,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: _page,
            border: Border(bottom: _line),
          ),
          padding:
              _sides + const EdgeInsets.symmetric(vertical: CivicSpacing.s16),
          child: Text(text, style: _words.copyWith(color: t.textSecondary)),
        ),
      ),
      rangeBuilder: (context, states) => ValueListenableBuilder(
        valueListenable: controller.range,
        builder: (context, range, _) {
          final isFocused = states.contains(WidgetState.focused);
          // One cell with the focus has its plate, and no second frame.
          final isOne =
              range?.firstRow == range?.lastRow && range?.columns.length == 1;
          return isFocused && isOne
              ? const SizedBox.expand()
              : DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: isFocused ? t.action : t.textSecondary,
                      width: CivicMetrics.edge,
                    ),
                  ),
                );
        },
      ),
      handleBuilder: (context) => Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: t.action,
          border: Border.all(color: t.background, width: CivicMetrics.edge),
        ),
      ),
      onRowsChanged: widget.onRowsChanged,
      onMessage: _say,
      editorBuilder: _editor,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
    );
    return civicSized(
      _style,
      RawDataGridMenu<R>(
        controller: controller,
        isEditable: widget.onRowsChanged != null || controller.savesChanges,
        semanticLabel: widget.semanticLabel,
        motion: RawMotion.spring(
          dampingRatio: spring.dampingRatio,
          stiffness: spring.stiffness,
        ),
        itemBuilder: (context, item, items, states) => CivicMenuRow(
          label: item.label,
          states: states,
          trailing: item.shortcut,
          checked: item.checked ?? false,
        ),
        dividerBuilder: (context) => const CivicMenuDivider(),
        surfaceBuilder: (context, info, rows) => civicRise(
          animation: info.animation,
          fromAbove: info.side == RawPopoverSide.below,
          child: CivicMenuPanel(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: info.maxSize.height),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: rows,
                ),
              ),
            ),
          ),
        ),
        builder: grid,
      ),
    );
  }
}
