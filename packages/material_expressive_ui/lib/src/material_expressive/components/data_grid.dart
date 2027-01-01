/// A table of thousands of rows whose cells people can select, copy and change.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../color.dart';
import '../component_themes.dart';
import '../elevation.dart';
import '../glyphs.dart';
import '../internal/tokens/keys.g.dart';
import '../motion.dart';
import '../parts/cap_label.dart';
import '../parts/change.dart';
import '../parts/corners.dart';
import '../parts/part_style.dart';
import '../spacing.dart';
import '../theme.dart';
import 'buttons.dart';
import 'menus.dart';
import 'overlays.dart';
import 'selection.dart';
import 'toast.dart';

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
/// sideways. For some dozens of rows use an [ExpressiveDataTable].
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
/// ExpressiveDataGrid<({String task, double hours})>(controller: entries, semanticLabel: 'Time entries')
/// ```
class ExpressiveDataGrid<R extends Object> extends StatefulWidget {
  /// A grid of the rows in [controller].
  const ExpressiveDataGrid({
    required this.controller,
    this.semanticLabel,
    this.layout = const RawTableLayout(),
    this.onLayoutChanged,
    this.onRowsChanged,
    this.cellBuilder,
    this.density,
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

  /// Builds a cell in place of its text, such as an [ExpressiveBadge]; return null for
  /// a cell with its text. A yes or no shows a check mark without it, or a
  /// checkbox where people can change it.
  final Widget? Function(BuildContext context, RawDataGridCell<R> cell)?
  cellBuilder;

  /// How tight the rows are: 52 high, and 4 less with each step. That of the
  /// theme when null.
  final ExpressiveDensity? density;

  /// The focus of the grid; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it comes, if nothing else has it.
  final bool autofocus;

  /// Its style, over [ExpressiveThemeData.dataTableTheme].
  ///
  /// `shape`, `corners` and `borderRadius` are for the whole grid, `padding` is
  /// that of a cell, of which only the sides count, and the height of
  /// `minimumSize` is that of a row. A sorted column and a selected row are
  /// `WidgetState.selected`. Uses only these, `backgroundColor`,
  /// `foregroundColor` and `textStyle`.
  final ExpressiveComponentThemeData? style;

  @override
  State<ExpressiveDataGrid<R>> createState() => _ExpressiveDataGridState<R>();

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
        DiagnosticsProperty<ExpressiveDensity>(
          'density',
          density,
          defaultValue: null,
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
        DiagnosticsProperty<ExpressiveComponentThemeData>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

class _ExpressiveDataGridState<R extends Object>
    extends State<ExpressiveDataGrid<R>> {
  // One menu for the cells, and for the columns while [_choices] has some.
  final _menu = MenuController();
  final _area = GlobalKey();
  List<RawMenuEntry>? _choices;

  // What all cells share.
  late ExpressiveThemeData _theme;
  late TextStyle _words, _strong;
  late EdgeInsets _sides;
  late bool _isLeft;
  late double _row, _head;
  // Whether a finger needs more room, and to see what it drags.
  late bool _finger;

  ExpressiveColorScheme get _colors => _theme.colors;
  Color get _line => _colors.outlineVariant;

  ExpressivePartStyle _styleIn(Set<WidgetState> states) =>
      ExpressivePartStyle(_theme.dataTableTheme, widget.style, states);

  // The column of the checkboxes, and a box.
  double get _boxes => _finger ? 48 : 44;
  static const double _box = ExpressiveSpacing.s20;

  // An arrow, the space from its middle to the words, and each step of a tree.
  static const double _arrowSize = ExpressiveSpacing.s20;
  static const double _step = ExpressiveSpacing.s16;

  double get _start => _isLeft ? _sides.left : _sides.right;
  double get _end => _isLeft ? _sides.right : _sides.left;

  // A cell's background with its lines, and a [frame] over them.
  Widget _ground({
    required Color fill,
    required Set<WidgetState> states,
    RawDataGridPin? pinned,
    Color? line,
    Color? frame,
    Color? end,
    bool isFoot = false,
    AlignmentGeometry alignment = Alignment.center,
    EdgeInsetsGeometry? padding,
    Widget? child,
  }) {
    final isMoved = states.contains(WidgetState.dragged);
    BorderSide side(Color? color) =>
        color == null ? BorderSide.none : BorderSide(color: color);
    final moved = isMoved ? _colors.outline : null;
    final under = states.contains(WidgetState.scrolledUnder) && !isMoved
        ? _line
        : null;
    var content = child;
    if (padding != null) content = Padding(padding: padding, child: content);
    Widget box = DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        // Above the totals, over the line of the last row.
        boxShadow: isFoot
            ? [BoxShadow(color: _line, offset: const Offset(0, -1))]
            : null,
        border: BorderDirectional(
          bottom: side(line),
          start: side(moved ?? (pinned == RawDataGridPin.end ? under : null)),
          end: side(
            moved ?? end ?? (pinned == RawDataGridPin.start ? under : null),
          ),
        ),
      ),
      child: Align(alignment: alignment, child: content),
    );
    if (frame != null) {
      box = DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: ShapeDecoration(shape: _frame(frame)),
        child: box,
      );
    }
    return box;
  }

  OutlinedBorder _frame(Color color) => _theme.shapes.extraSmall.copyWith(
    side: BorderSide(color: color, width: 2),
  );

  AlignmentGeometry _sideOf(RawDataGridColumn<R> column) => column.numeric
      ? AlignmentDirectional.centerEnd
      : AlignmentDirectional.centerStart;

  Widget _heading(BuildContext context, RawDataGridHeading<R> heading) {
    final RawDataGridHeading(:column, :sort, :states) = heading;
    final c = _colors;
    final over =
        !states.contains(WidgetState.dragged) &&
        (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed));
    final canSize = widget.onLayoutChanged != null && column.resizable;
    final words = _styleIn({...states, if (sort != null) WidgetState.selected})
        .text(
          _theme.type.labelLarge,
          color: sort != null || over && column.sortable
              ? c.onSurface
              : c.onSurfaceVariant,
        );
    final page = _fill(const {});
    return _ground(
      fill: over && column.sortable
          ? _theme.stateLayers.composite(page, c.onSurface, {
              if (states.contains(WidgetState.pressed))
                WidgetState.pressed
              else
                WidgetState.hovered,
            })
          : page,
      states: states,
      pinned: column.pinned,
      line: _line,
      frame: states.contains(WidgetState.focused) ? c.secondary : null,
      // Where people can drag it.
      end: over && canSize && !_finger ? _line : null,
      alignment: column.selectsRows ? Alignment.center : _sideOf(column),
      padding: column.selectsRows ? null : _sides,
      child: column.selectsRows
          ? _selectAll(heading)
          : DefaultTextStyle(
              style: words,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (column.numeric) _sortMark(column, sort, words, over),
                  Flexible(
                    child:
                        column.labelWidget ??
                        _centred(
                          Text(
                            column.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                  ),
                  if (!column.numeric) _sortMark(column, sort, words, over),
                ],
              ),
            ),
    );
  }

  // The arrow of a sorted column. Under a mouse a column that isn't sorted has a
  // faint one.
  Widget _sortMark(
    RawDataGridColumn<R> column,
    RawSortDirection? sort,
    TextStyle words,
    bool over,
  ) {
    if (sort == null && !(over && column.sortable)) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: column.numeric
          ? const EdgeInsetsDirectional.only(
              end: ExpressiveSpacing.s4,
              bottom: 1,
            )
          : const EdgeInsetsDirectional.only(
              start: ExpressiveSpacing.s4,
              bottom: 1,
            ),
      child: ExpressiveGlyph(
        sort == RawSortDirection.descending
            ? RawGlyph.sortDescending
            : RawGlyph.sortAscending,
        size: 18,
        color: sort == null ? words.color!.withValues(alpha: .38) : words.color,
      ),
    );
  }

  Widget? _selectAll(RawDataGridHeading<R> heading) =>
      switch (heading.selection) {
        null => null,
        final selection => _checkbox(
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

  // A checkbox that takes no keyboard. It is in the middle of its own column, and
  // starts where the texts do in another.
  Widget _checkbox({
    required bool? value,
    required ValueChanged<bool>? onChanged,
    String? semanticLabel,
    bool selects = true,
  }) {
    final room = _finger ? 48.0 : 40.0, shift = (room - _box) / 2;
    final box = RawTapTargetScope(
      targets: RawTapTargets(
        touch: Size.square(room),
        pointer: Size.square(room),
      ),
      child: ExcludeFocus(
        child: ExpressiveCheckbox(
          value: value,
          tristate: value == null,
          semanticLabel: semanticLabel,
          onChanged: onChanged,
        ),
      ),
    );
    return selects
        ? box
        : Transform.translate(
            offset: Offset(_isLeft ? -shift : shift, 0),
            child: box,
          );
  }

  TextStyle _type(RawDataGridColumn<R> column, TextStyle style) =>
      column.numeric
      ? style.copyWith(fontFeatures: const [FontFeature.tabularFigures()])
      : style;

  // The background of a chosen cell.
  Color _chosen(Color under) => Color.alphaBlend(
    _colors.primary.withValues(
      alpha: _theme.brightness == Brightness.dark ? .16 : .12,
    ),
    under,
  );

  // The background of a row.
  Color _fill(Set<WidgetState> states, {bool isRowSelected = false}) {
    final c = _colors, over = states.contains(WidgetState.hovered);
    final at = {
      if (over) WidgetState.hovered,
      if (isRowSelected) WidgetState.selected,
    };
    final page =
        _styleIn(at).background ??
        (isRowSelected ? c.secondaryContainer : c.surface);
    final own = over
        ? _theme.stateLayers.composite(page, c.onSurface, const {
            WidgetState.hovered,
          })
        : page;
    return states.contains(WidgetState.selected) &&
            !isRowSelected &&
            !states.contains(WidgetState.focused)
        ? _chosen(own)
        : own;
  }

  // The arrow that opens a group or a row of a tree, with the space before it. A
  // row that holds nothing keeps the space, so that all names stand in a line.
  // In a line that starts in the column of the checkboxes ([underBoxes]), the first
  // arrow is under those and the names are under the texts.
  Widget _arrow({
    required int depth,
    required bool isOpen,
    required VoidCallback? onTap,
    required Color color,
    bool underBoxes = false,
  }) {
    const words = _arrowSize + ExpressiveSpacing.s8;
    // The space before the arrow, and what there is before the words.
    final (before, whole) = switch (depth) {
      _ when !underBoxes => (
        _start + _step * depth,
        _start + words + _step * depth,
      ),
      0 => ((_boxes - _arrowSize) / 2, _boxes + _start),
      _ => (
        _boxes + _start + _step * (depth - 1),
        _boxes + _start + words + _step * (depth - 1),
      ),
    };
    if (onTap == null) return SizedBox(width: whole);
    return _opens(
      onTap,
      Padding(
        padding: EdgeInsetsDirectional.only(
          start: before,
          end: math.max(0, whole - before - _arrowSize),
          bottom: 1,
        ),
        child: Center(
          widthFactor: 1,
          child: ExpressiveSpringValue(
            value: isOpen ? 0 : (_isLeft ? -.25 : .25),
            motion: ExpressiveMotionKey.fastSpatial,
            builder: (context, turns, child) =>
                Transform.rotate(angle: turns * math.pi * 2, child: child),
            child: ExpressiveGlyph(
              RawGlyph.expand,
              size: _arrowSize,
              color: color,
            ),
          ),
        ),
      ),
    );
  }

  // One line of words on the middle of its row by its capitals, as in the other
  // tables, above the [_line] at the bottom.
  Widget _centred(Widget words, {bool hasLine = true}) => Padding(
    padding: EdgeInsets.only(bottom: hasLine ? 1 : 0),
    child: expressiveCapLabel(words),
  );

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
    final ink =
        _styleIn({
          if (states.contains(WidgetState.hovered)) WidgetState.hovered,
          if (isRowSelected) WidgetState.selected,
        }).foreground ??
        (isRowSelected ? c.onSecondaryContainer : _words.color!);
    final style = _type(column, _words.copyWith(color: ink));
    var child =
        widget.cellBuilder?.call(context, cell) ??
        switch (cell.value) {
          final bool yes when cell.onChanged != null => _checkbox(
            value: yes,
            semanticLabel: column.label,
            onChanged: cell.onChanged,
            selects: column.selectsRows,
          ),
          true => ExpressiveGlyph(
            RawGlyph.check,
            size: ExpressiveSpacing.s20,
            color: ink,
            semanticLabel: text,
          ),
          false => Semantics(label: text),
          _ => _centred(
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
      final sign = Padding(
        padding: const EdgeInsets.only(bottom: 1),
        child: _alert(),
      );
      child = Row(
        spacing: ExpressiveSpacing.s8,
        children: [
          if (column.numeric) sign,
          Expanded(
            child: Align(alignment: align, heightFactor: 1, child: child),
          ),
          if (!column.numeric) sign,
        ],
      );
    }
    final box = _ground(
      fill: _fill(states, isRowSelected: isRowSelected),
      states: states,
      pinned: column.pinned,
      line: _line,
      frame: error != null
          ? c.error
          : states.contains(WidgetState.focused)
          ? c.primary
          : null,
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
                _arrow(
                  depth: depth,
                  isOpen: cell.isOpen,
                  onTap: cell.onToggle,
                  color: isRowSelected ? ink : c.onSurfaceVariant,
                ),
                Expanded(
                  child: Align(alignment: align, heightFactor: 1, child: child),
                ),
              ],
            ),
    );
    return error == null
        ? box
        : ExpressiveTooltip.plain(message: Text(error), child: box);
  }

  Widget _alert() => ExpressiveGlyph(
    RawGlyph.error,
    size: ExpressiveSpacing.s20,
    color: _colors.error,
  );

  // A cell of a group's line, or of the line with the totals.
  Widget _summary(BuildContext context, RawDataGridSummary<R> summary) {
    final RawDataGridSummary(:column, :states, :label, :text) = summary;
    final words = RawWidgetsLocalizations.of(context),
        c = _colors,
        isFoot = summary.groupedBy == null;
    Widget line(String text, TextStyle style, {String? semanticsLabel}) =>
        _centred(
          Text(
            text,
            style: style,
            semanticsLabel: semanticsLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          hasLine: !isFoot,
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
                  color: c.onSurfaceVariant,
                  underBoxes: column.selectsRows,
                ),
              Flexible(child: line(label, _strong)),
              if (!isFoot) ...[
                const SizedBox(width: ExpressiveSpacing.s8),
                line(
                  words.formatDecimal(summary.rowCount),
                  _words,
                  semanticsLabel: words.rowCountLabel(summary.rowCount),
                ),
              ],
              if (total != null) ...[
                const SizedBox(width: ExpressiveSpacing.s8),
                const Spacer(),
                total,
              ],
            ],
          );
    final isChosen =
        states.contains(WidgetState.selected) &&
        !states.contains(WidgetState.focused);
    final cell = _ground(
      fill: !isFoot
          ? _fill(states)
          : isChosen
          ? _chosen(c.surfaceContainer)
          : c.surfaceContainer,
      states: states,
      pinned: column.pinned,
      line: isFoot ? null : _line,
      frame: states.contains(WidgetState.focused) ? c.primary : null,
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
  // pulse would draw all eyes.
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
              // Not all as long, as texts aren't.
              widthFactor: column.numeric ? .5 : const [.8, .6, .7][index % 3],
              child: SizedBox(
                height: MediaQuery.textScalerOf(context)
                    .scale(_words.fontSize!),
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: _colors.secondaryContainer,
                    shape: _theme.shapes.full,
                  ),
                ),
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
        color: _fill(const {}),
        border: Border(bottom: BorderSide(color: _line)),
      ),
      padding: _sides + const EdgeInsets.only(top: 1),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: Wrap(
          spacing: ExpressiveSpacing.s8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: ExpressiveSpacing.s8,
              children: [
                _alert(),
                Flexible(child: Text(words.searchFailedMessage, style: _words)),
              ],
            ),
            RawTapTargetScope(
              targets: const RawTapTargets(
                touch: Size.square(48),
                pointer: Size.square(32),
              ),
              child: ExpressiveTextButton(
                onPressed: retry,
                size: ExpressiveButtonSize.extraSmall,
                child: Text(words.retryButtonLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // The words stand where they do in the cell. Several lines and what is wrong go
  // over the rows below.
  Widget _editor(BuildContext context, RawDataGridEditor<R> editor) {
    final c = _colors, error = editor.errorText, column = editor.column;
    return ExpressiveSurface(
      color: _fill(const {}),
      shape: _theme.shapes.extraSmall,
      side: BorderSide(color: error == null ? c.primary : c.error, width: 2),
      shadowElevation: ExpressiveElevationLevel.level2,
      child: Padding(
        padding: _sides,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: _row),
              child: Center(
                heightFactor: 1,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: DefaultTextStyle.merge(
                    style: _type(column, _words),
                    child: _centred(editor.field),
                  ),
                ),
              ),
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: ExpressiveSpacing.s8),
                child: Row(
                  mainAxisAlignment: column.numeric
                      ? MainAxisAlignment.end
                      : MainAxisAlignment.start,
                  spacing: ExpressiveSpacing.s8,
                  children: [
                    _alert(),
                    Flexible(
                      child: Text(
                        error,
                        style: _theme.type.bodySmall.copyWith(color: c.error),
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
  RawToastController? _said;

  RawToastController? _message(
    String words, {
    String? action,
    VoidCallback? onAction,
    ExpressiveSnackBarDuration? duration,
  }) {
    if (RawToaster.maybeOf(context) == null) return null;
    _said?.dismiss();
    return _said = showExpressiveSnackBar(
      context,
      words,
      actionLabel: action,
      onAction: onAction,
      duration:
          duration ?? (action == null ? null : ExpressiveSnackBarDuration.long),
    );
  }

  // Unless there is another by now.
  void _takeAway(RawToastController? message) {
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
            duration: ExpressiveSnackBarDuration.indefinite,
          );
    final went = await fetch.result;
    if (!mounted) return;
    switch (went) {
      case RawDataGridFetchResult.done when fetch.copies:
        _message(words.copiedLabel);
      case RawDataGridFetchResult.done || RawDataGridFetchResult.cancelled:
        _takeAway(busy);
      case RawDataGridFetchResult.late:
        // The press on the button is what the browser asks for.
        _message(
          rows ?? words.loadingLabel,
          action: words.copyButtonLabel,
          onAction: fetch.again,
        );
      case RawDataGridFetchResult.failed:
        _message(
          words.searchFailedMessage,
          action: words.retryButtonLabel,
          onAction: fetch.again,
        );
      case RawDataGridFetchResult.tooMany:
        _message(words.rowLimitLabel(RawDataGridFetch.rowLimit));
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
        motion: expressiveMotionOf(context, ExpressiveMotionKey.fastSpatial),
        onOpenChangeRequested: (request) {
          if (request.open) setState(() => _choices = null);
          return true;
        },
        itemBuilder: (context, entry, level, states) => expressiveMenuRow(
          context,
          entry,
          states,
          hasChecks: _choices != null,
        ),
        dividerBuilder: expressiveMenuLine,
        surfaceBuilder: expressiveMenuPane,
        child: child,
      ),
    );
  }

  // The end of a heading, which people drag.
  Widget _edge(BuildContext context, Set<WidgetState> states) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: states.contains(WidgetState.dragged)
        ? Container(width: 2, color: _colors.primary)
        : _finger
        ? Container(
            width: 4,
            height: 20,
            margin: const EdgeInsetsDirectional.only(end: 4),
            decoration: ShapeDecoration(
              shape: const StadiumBorder(),
              color: _line,
            ),
          )
        : null,
  );

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller,
        words = RawWidgetsLocalizations.of(context);
    final t = _theme = context.expressiveTheme, c = t.colors;
    final own = _styleIn(const {}), direction = Directionality.of(context);
    _isLeft = direction == TextDirection.ltr;
    _words = own.text(t.type.bodyMedium, color: c.onSurface);
    _strong = own.text(t.type.titleSmall, color: c.onSurface);
    _sides =
        (own.padding ??
                const EdgeInsets.symmetric(horizontal: ExpressiveSpacing.s16))
            .resolve(direction)
            .copyWith(top: 0, bottom: 0);
    final targets = RawTapTargets.of(context),
        density = widget.density ?? t.density;
    _finger = targets.inputOn() == RawInput.touch;
    // What the text needs more at the size the user has set.
    final line = _words.fontSize! * (_words.height ?? 1.2),
        grown = math.max(
          0.0,
          MediaQuery.textScalerOf(context).scale(line) - line,
        );
    double high(double own) => math.max(
      (own + grown).roundToDouble(),
      _finger ? targets.sizeOn().height : 32,
    );
    _row = high(own.minimumSize?.height ?? density.height(52));
    _head = high(density.height(56));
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
      motion: expressiveMotionOf(context, ExpressiveMotionKey.defaultSpatial),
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
                    border: Border.all(
                      color: isFocused ? c.primary : c.outline,
                    ),
                  ),
                );
        },
      ),
      handleBuilder: (context) => Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: c.primary,
          border: Border.all(color: c.surface, width: 2),
        ),
      ),
      onRowsChanged: widget.onRowsChanged,
      onLeftOut: (count) => _message(words.valuesLeftOutLabel(count)),
      onFetch: (fetch) => unawaited(_fetching(fetch)),
      onRefused: _refused,
      editorBuilder: _editor,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
    );
    final shape = expressiveOutline(
      t,
      own.layered,
      const {},
      t.shapes.medium.copyWith(
        side: own.side ?? BorderSide(color: own.outline ?? _line),
      ),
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
                              padding: const EdgeInsets.all(
                                ExpressiveSpacing.s16,
                              ),
                              child: Text(
                                controller.rows.isEmpty
                                    ? words.noDataLabel
                                    : words.noResultsLabel,
                                textAlign: TextAlign.center,
                                style: _words.copyWith(
                                  color: c.onSurfaceVariant,
                                ),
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
