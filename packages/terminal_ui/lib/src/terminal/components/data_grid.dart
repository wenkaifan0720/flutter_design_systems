/// A table of thousands of rows that people arrange, copy from and type in.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../brackets.dart';
import '../glyphs.dart';
import '../grid.dart';
import '../primitives/box.dart';
import '../primitives/control.dart';
import '../primitives/menu.dart';
import '../primitives/pointer.dart';
import '../primitives/style_slots.dart';
import '../primitives/words.dart';
import '../style.dart';
import '../theme.dart';
import 'button.dart';
import 'containers.dart';
import 'feedback.dart';
import 'key_hint.dart';
import 'overlays.dart';
import 'wayfinding.dart';

/// A table of thousands of rows that scrolls down under its headings and
/// sideways. For some dozens of rows use a [TermDataTable].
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
/// TermDataGrid<({String payee, double amount})>(
///   controller: entries,
///   semanticLabel: 'Entries',
/// )
/// ```
class TermDataGrid<R extends Object> extends StatefulWidget {
  /// A grid of the rows in [controller].
  const TermDataGrid({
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

  /// Builds a cell in place of its text, such as a [TermTag]; return null for
  /// a cell with its text. A yes or no shows a check mark without it, or a
  /// checkbox where people can change it.
  final Widget? Function(BuildContext context, RawDataGridCell<R> cell)?
  cellBuilder;

  /// The focus of the grid; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it comes, if nothing else has it.
  final bool autofocus;

  /// Its style, over [TermComponentThemes.table]. `backgroundColor` is that of
  /// a selected row, `sideColor` that of the line below the headings, and
  /// `padding` that of a cell, of which it uses the sides.
  ///
  /// Doesn't use `mouseCursor`.
  final TermStyle? style;

  @override
  State<TermDataGrid<R>> createState() => _TermDataGridState<R>();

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
      ..add(DiagnosticsProperty<TermStyle>('style', style, defaultValue: null));
  }
}

class _TermDataGridState<R extends Object> extends State<TermDataGrid<R>> {
  late TermThemeData _theme;
  late TermGrid _grid;
  late TermGlyphs _glyphs;
  late RawStyleOf _style;
  late TextStyle _words;
  late TextStyle _strong;
  late EdgeInsets _sides;
  late bool _isLeft;
  late double _row;
  // Whether a finger needs more room, and to see what it drags.
  late bool _finger;
  late BorderSide _rule;

  double get _start => _isLeft ? _sides.left : _sides.right;
  double get _end => _isLeft ? _sides.right : _sides.left;

  // The cells of a checkbox with room round it.
  double get _boxes => _grid.cols(_finger ? math.max(5, _grid.colsIn(54)) : 5);

  // A cell's background. One with the focus is under the cursor.
  Widget _ground({
    required Color fill,
    required Set<WidgetState> states,
    RawDataGridPin? pinned,
    BorderSide head = BorderSide.none,
    BorderSide foot = BorderSide.none,
    BorderSide end = BorderSide.none,
    AlignmentGeometry alignment = Alignment.center,
    EdgeInsetsGeometry padding = EdgeInsets.zero,
    bool isBox = false,
    Widget? child,
  }) {
    final isMoved = states.contains(WidgetState.dragged),
        isOver = states.contains(WidgetState.scrolledUnder),
        isLast = pinned == RawDataGridPin.end;
    Widget content = Padding(
      padding: padding,
      child: Align(alignment: alignment, child: child),
    );
    if (states.contains(WidgetState.focused)) {
      content = CustomPaint(
        painter: TermCursorPainter(
          grid: _grid,
          amount: 1,
          color: _theme.cursorColor,
          knockout: _theme.onAccent,
          stroke: _rule.width,
          shape: _theme.cursor.shape,
          // A checkbox has its own.
          brackets: isBox ? TermBrackets.none : _theme.brackets.cell,
          glyphStyle: _theme.textStyle,
        ),
        child: TermTheme(data: termUnderCursor(_theme, 1), child: content),
      );
    }
    return ColoredBox(
      color: fill,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: BorderDirectional(
            top: head,
            bottom: foot,
            start: isMoved || isOver && isLast ? _rule : BorderSide.none,
            end: isMoved || isOver && !isLast ? _rule : end,
          ),
        ),
        child: content,
      ),
    );
  }

  AlignmentGeometry _sideOf(RawDataGridColumn<R> column) => column.numeric
      ? AlignmentDirectional.centerEnd
      : AlignmentDirectional.centerStart;

  // The colour of a text, which the cursor turns.
  Color _ink(Color color, Set<WidgetState> states) =>
      states.contains(WidgetState.focused)
      ? termCursorTextColor(_theme, color, 1)
      : color;

  Widget _said(String text, TextStyle style, {String? semanticsLabel}) => Text(
    text,
    style: style,
    semanticsLabel: semanticsLabel,
    maxLines: 1,
    softWrap: false,
    overflow: TextOverflow.ellipsis,
  );

  Widget _heading(BuildContext context, RawDataGridHeading<R> heading) {
    final RawDataGridHeading(:column, :sort, :states) = heading;
    final t = _theme;
    final isMoved = states.contains(WidgetState.dragged),
        isPressed =
            !isMoved && column.sortable && states.contains(WidgetState.pressed),
        isOver = !isMoved && termHovered(states);
    final arrow = switch (sort) {
      RawSortDirection.ascending => _glyphs.sortAscending,
      RawSortDirection.descending => _glyphs.sortDescending,
      null => null,
    };
    final style = _strong.copyWith(
      color: isPressed
          ? t.background
          : column.sortable && isOver
          ? t.accent
          : sort != null
          ? t.foreground
          : t.dim,
      decoration: column.sortable && !isPressed
          ? TextDecoration.underline
          : null,
      decorationColor: t.rule,
    );
    Widget? child;
    if (column.selectsRows) {
      child = switch (heading.selection) {
        null => null,
        final selection => _box(
          value: switch (selection) {
            RawDataTableSelection.all => true,
            RawDataTableSelection.none => false,
            RawDataTableSelection.some => null,
          },
          onPressed: heading.onSelectAll,
        ),
      };
    } else {
      final name = Flexible(
        child: termLabel(
          context,
          column.labelWidget ?? Text(column.label),
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: style,
        ),
      );
      final sign = arrow == null
          ? null
          : Text(arrow, style: style.copyWith(decoration: TextDecoration.none));
      child = ColoredBox(
        color: isPressed ? t.foreground : _clear,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: _grid.cellWidth,
          // Before the name over numbers, so that the name ends over theirs.
          children: column.numeric ? [?sign, name] : [name, ?sign],
        ),
      );
    }
    return _ground(
      isBox: column.selectsRows,
      fill: isMoved ? termRowShade(t) : t.background,
      states: states,
      pinned: column.pinned,
      foot:
          _style.side ??
          (_style.sideColor == null
              ? _rule
              : _rule.copyWith(color: _style.sideColor)),
      // Where people can drag it.
      end:
          isOver &&
              !_finger &&
              widget.onLayoutChanged != null &&
              column.resizable
          ? _rule
          : BorderSide.none,
      alignment: column.selectsRows ? Alignment.center : _sideOf(column),
      padding: column.selectsRows ? EdgeInsets.zero : _sides,
      child: child,
    );
  }

  // A checkbox of three characters, as in a [TermDataTable].
  Widget _box({
    required bool? value,
    required VoidCallback? onPressed,
    String? semanticLabel,
    AlignmentGeometry alignment = Alignment.center,
    Set<WidgetState> states = const {},
  }) => ExcludeFocus(
    child: RawButton(
      onPressed: onPressed,
      role: RawButtonRole.checkbox,
      checked: value ?? false,
      mixed: value == null,
      semanticLabel: semanticLabel,
      excludeSemantics: true,
      builder: (context, own, _) {
        final t = _theme, isPressed = own.contains(WidgetState.pressed);
        return SizedBox.expand(
          child: Align(
            alignment: alignment,
            child: ColoredBox(
              color: isPressed ? t.foreground : _clear,
              child: _mark(
                value,
                isPressed
                    ? t.background
                    : _ink(
                        onPressed != null && termHovered(own)
                            ? t.accent
                            : value == false
                            ? t.dim
                            : t.accent,
                        states,
                      ),
              ),
            ),
          ),
        );
      },
    ),
  );

  Widget _mark(bool? value, Color color) => Text(
    switch (value) {
      true => '[${_glyphs.checkbox}]',
      false => '[ ]',
      null => '[${_glyphs.checkboxMixed}]',
    },
    style: _words.copyWith(color: color),
    maxLines: 1,
    softWrap: false,
  );

  Color _fill(Set<WidgetState> states, {bool isRowSelected = false}) =>
      isRowSelected
      ? _style.backgroundColor ?? termRowShade(_theme)
      : states.contains(WidgetState.selected)
      ? Color.alphaBlend(_theme.accent.withValues(alpha: .2), _theme.background)
      : _theme.background;

  // The arrow that opens a group or a row of a tree, with the cells before it. A row
  // that holds nothing keeps them, so that all names stand in a line.
  Widget _opener({
    required int depth,
    required bool isOpen,
    required VoidCallback? onTap,
    Set<WidgetState> states = const {},
  }) {
    // A finger has more room before the name.
    final cells = _finger ? math.max(2, _grid.colsIn(44)) : 2;
    final sign = SizedBox(
      width: _start + _grid.cols(2 * depth + cells),
      height: double.infinity,
      child: onTap == null
          ? null
          : Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: _start + _grid.cols(2 * depth + (cells > 2 ? 1 : 0)),
                ),
                child: ExcludeSemantics(
                  child: Text(
                    isOpen
                        ? _glyphs.expanded
                        : _isLeft
                        ? _glyphs.collapsed
                        : _glyphs.collapsedRtl,
                    style: _words.copyWith(color: _ink(_theme.dim, states)),
                  ),
                ),
              ),
            ),
    );
    return onTap == null
        ? sign
        : GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: onTap,
            child: sign,
          );
  }

  Widget _cell(BuildContext context, RawDataGridCell<R> cell) {
    final RawDataGridCell(:column, :states, :text, :depth) = cell;
    final t = _theme, error = cell.errorText;
    final style = _words.copyWith(
      color: _ink(error == null ? _words.color! : t.danger, states),
    );
    final align = column.selectsRows ? Alignment.center : _sideOf(column);
    final own = widget.cellBuilder?.call(context, cell);
    final isBox =
        own == null &&
        cell.value is bool &&
        (column.selectsRows || cell.onChanged != null);
    Widget child = own != null
        ? DefaultTextStyle.merge(style: style, child: own)
        : switch (cell.value) {
            final bool yes when isBox => _box(
              value: yes,
              semanticLabel: column.label,
              alignment: align,
              states: states,
              onPressed: switch (cell.onChanged) {
                null => null,
                final change => () => change(!yes),
              },
            ),
            final bool yes => Semantics(
              label: text,
              child: yes
                  ? ExcludeSemantics(child: Text(_glyphs.check, style: style))
                  : null,
            ),
            _ => _said(text, style),
          };
    if (error != null) {
      // Numbers still end in a line.
      final sign = ExcludeSemantics(child: Text(_glyphs.cross, style: style));
      child = Row(
        spacing: _grid.cellWidth,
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
      fill: error == null
          ? _fill(states, isRowSelected: cell.isRowSelected)
          : termTagGround(t.danger, t.background),
      isBox: isBox,
      states: states,
      pinned: column.pinned,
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
                  onTap: cell.onToggle,
                  states: states,
                ),
                Expanded(
                  child: Align(alignment: align, heightFactor: 1, child: child),
                ),
              ],
            ),
    );
    return error == null ? box : TermTooltip(message: error, child: box);
  }

  // A cell of a group's line, or of the line with the totals.
  Widget _summary(BuildContext context, RawDataGridSummary<R> summary) {
    final RawDataGridSummary(:column, :states, :label, :text) = summary;
    final t = _theme, words = RawWidgetsLocalizations.of(context);
    final isFoot = summary.groupedBy == null;
    final strong = _strong.copyWith(color: _ink(_words.color!, states));
    // A sum that is wider than its column is smaller, never cut.
    final total = text.isEmpty
        ? null
        : FittedBox(fit: BoxFit.scaleDown, child: _said(text, strong));
    final line = label == null
        ? null
        : Row(
            spacing: _grid.cellWidth,
            children: [
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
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
                        onTap: summary.onToggle,
                        states: states,
                      ),
                    Flexible(child: _said(label, strong)),
                  ],
                ),
              ),
              if (!isFoot)
                _said(
                  words.formatDecimal(summary.rowCount),
                  _words.copyWith(color: _ink(t.dim, states)),
                  semanticsLabel: words.rowCountLabel(summary.rowCount),
                ),
              if (total != null) ...[const Spacer(), total],
            ],
          );
    final cell = _ground(
      fill: _fill(states),
      states: states,
      pinned: column.pinned,
      head: isFoot ? _rule : BorderSide.none,
      alignment: line != null ? Alignment.center : _sideOf(column),
      padding: line == null ? _sides : EdgeInsetsDirectional.only(end: _end),
      child: line ?? total,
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

  // A cell whose row isn't there yet, as a line of a [TermSkeleton].
  Widget _placeholder(
    BuildContext context,
    RawDataGridPlaceholder<R> placeholder,
  ) {
    final RawDataGridPlaceholder(:column, :states, :index) = placeholder;
    final t = _theme;
    return _ground(
      fill: _fill(states),
      states: states,
      pinned: column.pinned,
      alignment: _sideOf(column),
      padding: _sides,
      child: !placeholder.isLate || column.selectsRows
          ? null
          : FractionallySizedBox(
              // As words are: not all as long.
              widthFactor: column.numeric
                  ? .4
                  : .4 + (index * 7 + column.label.hashCode) % 6 / 10,
              child: SizedBox(
                height: _grid.fontSize,
                child: ColoredBox(color: termRowShade(t)),
              ),
            ),
    );
  }

  // In place of the first row that couldn't be loaded, and as high.
  Widget _failure(BuildContext context, Object _, VoidCallback retry) {
    final t = _theme, words = RawWidgetsLocalizations.of(context);
    return Container(
      constraints: BoxConstraints(minHeight: _row),
      color: t.background,
      padding: _sides,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: Wrap(
          spacing: _grid.cols(2),
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: _grid.cellWidth,
              children: [
                ExcludeSemantics(
                  child: Text(
                    _glyphs.cross,
                    style: _strong.copyWith(color: t.danger),
                  ),
                ),
                Flexible(
                  child: Text(_small(words.searchFailedMessage), style: _words),
                ),
              ],
            ),
            TermButton(
              label: Text(_small(words.retryButtonLabel)),
              onPressed: retry,
            ),
          ],
        ),
      ),
    );
  }

  // The words stand where they do in the cell. Several lines and what is wrong go
  // over the rows below.
  Widget _editor(BuildContext context, RawDataGridEditor<R> editor) {
    final t = _theme, error = editor.errorText, column = editor.column;
    return DecoratedBox(
      decoration: BoxDecoration(color: t.surface),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border.all(
            color: error == null ? t.accent : t.danger,
            width: _rule.width,
          ),
        ),
        child: Padding(
          padding: _sides,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(minHeight: _row),
                child: Align(
                  heightFactor: 1,
                  child: DefaultTextStyle.merge(
                    style: _words,
                    child: editor.field,
                  ),
                ),
              ),
              if (error != null)
                Text(
                  error,
                  textAlign: column.numeric ? TextAlign.end : null,
                  style: _words.copyWith(color: t.danger),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // In lower case, but for the app's own words in quotes or after a colon.
  String _small(String words) {
    final own = words.indexOf(RegExp('[“:]'));
    return own < 0
        ? termSmall(context, words)
        : termSmall(context, words.substring(0, own)) + words.substring(own);
  }

  void _say(RawDataGridMessage message) {
    if (RawToaster.maybeOf(context) == null) return;
    final shown = showTermToast(
      context,
      message: _small(message.text),
      tone: switch (message.kind) {
        RawDataGridMessageKind.loading => TermTone.neutral,
        RawDataGridMessageKind.success => TermTone.success,
        RawDataGridMessageKind.info => TermTone.info,
        RawDataGridMessageKind.warning => TermTone.warning,
        RawDataGridMessageKind.error => TermTone.error,
      },
      actionLabel: switch (message.actionLabel) {
        null => null,
        final label => _small(label),
      },
      onAction: message.onAction,
      duration: message.kind == RawDataGridMessageKind.loading
          ? const Duration(seconds: 30)
          : const Duration(seconds: 4),
    );
    unawaited(
      message.done?.then((_) {
        // Unless there is another by now.
        if (!shown.isReplaced) shown.dismiss();
      }),
    );
  }

  // The end of a heading, which people drag.
  Widget _edge(BuildContext context, Set<WidgetState> states) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: states.contains(WidgetState.dragged)
        ? Container(width: _rule.width * 2, color: _theme.accent)
        : _finger
        ? Container(
            width: _rule.width,
            height: _grid.lineHeight,
            margin: EdgeInsetsDirectional.only(end: _grid.cellWidth / 2),
            color: _theme.dim,
          )
        : null,
  );

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final t = _theme = TermTheme.of(context);
    _grid = context.termGrid;
    _glyphs = context.termGlyphs;
    _style = RawStyleOf([widget.style, t.components.table], const {});
    _isLeft = Directionality.of(context) == TextDirection.ltr;
    _rule = BorderSide(color: t.rule, width: termStrokeWidth(t, _grid));
    _words = t.textStyle
        .merge(_style.textStyle)
        .copyWith(color: _style.foregroundColor ?? t.foreground);
    _strong = t.boldStyle.merge(_style.textStyle);
    final room = _style.padding(Directionality.of(context));
    _sides = EdgeInsets.only(
      left: room?.left ?? _grid.cellWidth,
      right: room?.right ?? _grid.cellWidth,
    );
    _finger = termForFingers(context);
    _row = math.max(_grid.lineHeight, termMinTapTargetSize(context).height);
    return ConstrainedBox(
      constraints: termConstraintsOf(_style),
      child: RawDataGridMenu<R>(
        controller: controller,
        isEditable: widget.onRowsChanged != null || controller.savesChanges,
        semanticLabel: widget.semanticLabel,
        motion: RawMotion.spring(
          dampingRatio: t.motion.reveal.dampingRatio,
          stiffness: t.motion.reveal.stiffness,
        ),
        itemBuilder: _menuRow,
        dividerBuilder: termMenuDivider,
        surfaceBuilder: (context, info, rows) =>
            IntrinsicWidth(child: termMenuPlate(context, info, rows)),
        builder: (context, chooseColumns) => RawDataGrid<R>(
          controller: controller,
          semanticLabel: widget.semanticLabel,
          rowExtent: _row,
          layout: widget.layout,
          onLayoutChanged: widget.onLayoutChanged,
          onChooseColumns: chooseColumns,
          motion: RawMotion.timed(
            duration: t.motion.screen,
            curve: Curves.linear,
          ),
          selectionExtent: _boxes,
          edgeExtent: _finger ? 24 : 8,
          edgeBuilder: _edge,
          headingBuilder: _heading,
          cellBuilder: _cell,
          summaryBuilder: _summary,
          placeholderBuilder: _placeholder,
          failureBuilder: _failure,
          emptyBuilder: (context, text) => Align(
            alignment: AlignmentDirectional.topStart,
            child: Padding(
              padding: _sides,
              child: Text(_small(text), style: _words.copyWith(color: t.dim)),
            ),
          ),
          rangeBuilder: (context, states) => DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(
                color: states.contains(WidgetState.focused) ? t.accent : t.dim,
                width: _rule.width,
              ),
            ),
          ),
          handleBuilder: (context) => Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: t.accent,
              border: Border.all(color: t.background, width: 2),
            ),
          ),
          onRowsChanged: widget.onRowsChanged,
          onMessage: _say,
          editorBuilder: _editor,
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
        ),
      ),
    );
  }

  // A column that is shown has a cross in its box, as a chosen row has.
  Widget _menuRow(
    BuildContext context,
    RawMenuEntry item,
    List<RawMenuEntry> items,
    Set<WidgetState> states,
  ) => TermMenuRow(
    // The name of a column is the app's.
    label: Text(item.checked == null ? _small(item.label) : item.label),
    states: states,
    leading: items.any((item) => item.checked != null)
        ? Text(switch (item.checked) {
            true => '[${_glyphs.checkbox}]',
            false => '[ ]',
            null => '   ',
          })
        : null,
    trailing: termKeysShown(context) ? item.shortcut : null,
  );

  static const Color _clear = Color(0x00000000);
}
