/// A table of thousands of rows that people arrange, copy from and type in.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import '../../book_marks.dart';
import '../../chrome_metrics.dart';
import '../../parts/cap_center.dart';
import '../../parts/content.dart';
import '../../parts/corners.dart';
import '../../parts/end_glyph.dart';
import '../../parts/option_paper.dart';
import '../../parts/rules.dart';
import '../../parts/styled.dart';
import '../../style.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../checkbox/checkbox.dart';
import '../toast.dart';
import '../tooltip/tooltip.dart';

/// A table of thousands of rows that scrolls down under its headings and
/// sideways. For some dozens of rows use a [LedgerDataTable].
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
/// LedgerDataGrid<({String payee, double amount})>(
///   controller: entries,
///   semanticLabel: 'Entries',
/// )
/// ```
class LedgerDataGrid<R extends Object> extends StatefulWidget {
  /// A grid of the rows in [controller].
  const LedgerDataGrid({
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

  /// Builds a cell in place of its text, such as a [LedgerTag]; return null for
  /// a cell with its text. A yes or no shows a check mark without it, or a
  /// [LedgerCheckbox] where people can change it.
  final Widget? Function(BuildContext context, RawDataGridCell<R> cell)?
  cellBuilder;

  /// The focus of the grid; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it comes, if nothing else has it.
  final bool autofocus;

  /// Its style, over [LedgerComponentThemes.dataTable]. `padding` is that of a
  /// cell, of which it uses the sides.
  ///
  /// Doesn't use `iconColor` and `iconSize`.
  final LedgerStyle? style;

  @override
  State<LedgerDataGrid<R>> createState() => _LedgerDataGridState<R>();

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
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      );
  }
}

class _LedgerDataGridState<R extends Object> extends State<LedgerDataGrid<R>> {
  late LedgerThemeData _theme;
  late RawStyleOf _style;
  late TextStyle _words;
  late TextStyle _figures;
  late EdgeInsets _sides;
  late bool _isLeft;
  late double _row;
  // Whether a finger needs more room, and to see what it drags.
  late bool _finger;

  // How much further in each level of a tree and of groups is.
  static const double _indent = LedgerSpacing.s16;

  // The paper that all rows are on.
  Color get _paper => _style.backgroundColor ?? _theme.background;

  Color get _hairline => _style.sideColor ?? _theme.hairline;

  double get _start => _isLeft ? _sides.left : _sides.right;
  double get _end => _isLeft ? _sides.right : _sides.left;

  // A cell's background with its lines. One with the focus is ruled twice at its
  // foot, as a field is.
  Widget _ground({
    required Color fill,
    required Set<WidgetState> states,
    RawDataGridPin? pinned,
    BorderSide? foot,
    AlignmentGeometry alignment = Alignment.center,
    EdgeInsetsGeometry padding = EdgeInsets.zero,
    List<Widget> rules = const [],
    Widget? child,
  }) {
    final t = _theme;
    final isMoved = states.contains(WidgetState.dragged);
    final moved = BorderSide(color: t.borderStrong);
    final box = DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        border: BorderDirectional(
          bottom: foot ?? BorderSide(color: _hairline),
          start: isMoved ? moved : BorderSide.none,
          end: isMoved ? moved : BorderSide.none,
        ),
      ),
      child: Padding(
        padding: padding,
        child: Align(alignment: alignment, child: child),
      ),
    );
    final margin = !isMoved && states.contains(WidgetState.scrolledUnder),
        isFocused = states.contains(WidgetState.focused);
    if (!margin && !isFocused && rules.isEmpty) return box;
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        box,
        if (isFocused)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 1.5 + LedgerChromeMetrics.focusGap + 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: t.textPrimary),
                  bottom: BorderSide(color: t.textPrimary, width: 1.5),
                ),
              ),
            ),
          ),
        // The two lines in the margin of a page.
        if (margin)
          for (final at in const [0.0, 3.0])
            PositionedDirectional(
              top: 0,
              bottom: 0,
              start: pinned == RawDataGridPin.end ? at : null,
              end: pinned == RawDataGridPin.end ? null : at,
              width: 1,
              child: ColoredBox(color: t.accentRule),
            ),
        ...rules,
      ],
    );
  }

  AlignmentGeometry _sideOf(RawDataGridColumn<R> column) => column.numeric
      ? AlignmentDirectional.centerEnd
      : AlignmentDirectional.centerStart;

  TextStyle _type(RawDataGridColumn<R> column) =>
      column.numeric ? _figures : _words;

  Widget _said(String text, TextStyle style, {String? semanticsLabel}) =>
      ledgerCapCenter(
        style,
        Text(
          text,
          style: style,
          semanticsLabel: semanticsLabel,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      );

  Widget _heading(BuildContext context, RawDataGridHeading<R> heading) {
    final RawDataGridHeading(:column, :sort, :states) = heading;
    final t = _theme;
    final isMoved = states.contains(WidgetState.dragged),
        isOver =
            !isMoved &&
            (states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.pressed));
    final sign = switch (sort) {
      _ when !column.sortable || sort == null && !isOver => null,
      RawSortDirection.ascending => (
        RawGlyph.sortAscending,
        LucideIcons.arrowUp,
      ),
      RawSortDirection.descending => (
        RawGlyph.sortDescending,
        LucideIcons.arrowDown,
      ),
      null => (RawGlyph.sortable, LucideIcons.arrowUpDown),
    };
    final head =
        _style.side ??
        BorderSide(color: _style.sideColor ?? t.headRule, width: 1.5);
    return _ground(
      fill: isMoved ? t.surfaceAlt : _paper,
      states: states,
      pinned: column.pinned,
      foot: head,
      rules: [
        // Where people can drag it.
        if (isOver &&
            !_finger &&
            widget.onLayoutChanged != null &&
            column.resizable)
          PositionedDirectional(
            top: 0,
            bottom: head.width,
            end: 0,
            width: 1,
            child: ColoredBox(color: t.border),
          ),
      ],
      alignment: column.selectsRows ? Alignment.center : _sideOf(column),
      padding: column.selectsRows ? EdgeInsets.zero : _sides,
      child: column.selectsRows
          ? switch (heading.selection) {
              null => null,
              final selection => _box(
                value: switch (selection) {
                  RawDataTableSelection.all => true,
                  RawDataTableSelection.none => false,
                  RawDataTableSelection.some => null,
                },
                onPressed: heading.onSelectAll,
              ),
            }
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: LedgerSpacing.s4,
              children: [
                Flexible(
                  child: ledgerCapCenter(
                    t.tag,
                    ledgerText(
                      column.labelWidget ?? Text(column.label),
                      upper: true,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _style.textStyleOver(
                        t.tag.colored(
                          isOver || sort != null
                              ? t.textPrimary
                              : t.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
                if (sign case (final role, final icon))
                  LedgerRoleGlyph(
                    role,
                    icon,
                    size: LedgerIconSize.i14,
                    color: sort == null ? t.textTertiary : t.textPrimary,
                  ),
              ],
            ),
    );
  }

  // The box of a selected row, as in a [LedgerDataTable]. The whole cell takes a
  // press.
  Widget _box({
    required bool? value,
    required VoidCallback? onPressed,
    String? semanticLabel,
  }) => ExcludeFocus(
    child: RawButton(
      onPressed: onPressed,
      role: RawButtonRole.checkbox,
      checked: value ?? false,
      mixed: value == null,
      semanticLabel: semanticLabel,
      builder: (context, states, _) => SizedBox.expand(
        child: Center(
          child: ExcludeSemantics(
            child: IgnorePointer(
              child: RawTapTargetScope(
                targets: const RawTapTargets(
                  touch: Size.zero,
                  pointer: Size.zero,
                ),
                child: LedgerCheckbox(
                  value: value,
                  tristate: true,
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  // A checkbox that takes no keyboard, with room round it to press. It is under its
  // heading.
  Widget _check({
    required bool isOn,
    required String semanticLabel,
    required ValueChanged<bool?> onChanged,
  }) {
    final room = Size.square(_finger ? 44 : 24);
    return RawTapTargetScope(
      targets: RawTapTargets(touch: room, pointer: room),
      child: ExcludeFocus(
        child: LedgerCheckbox(
          value: isOn,
          semanticLabel: semanticLabel,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Color _fill(Set<WidgetState> states, {bool isRowSelected = false}) =>
      !isRowSelected && states.contains(WidgetState.selected)
      ? Color.alphaBlend(_theme.accentSubtle, _paper)
      : isRowSelected
      ? _theme.selectedFill
      : states.contains(WidgetState.hovered)
      ? _theme.surfaceAlt
      : _paper;

  // The chevron that opens a group or a row of a tree, with the space before it. A
  // row that holds nothing keeps the space, so that all names stand in a line.
  Widget _opener({
    required int depth,
    required bool isOpen,
    required VoidCallback? onTap,
  }) {
    final size = MediaQuery.textScalerOf(context).scale(LedgerIconSize.i16),
        before = _start + _indent * depth,
        // A finger has 40 before the name.
        after = _finger
            ? math.max(LedgerSpacing.s12, 40 - _start - size)
            : LedgerSpacing.s8;
    final sign = SizedBox(
      width: before + size + after,
      height: double.infinity,
      child: onTap == null
          ? null
          : Padding(
              padding: EdgeInsetsDirectional.only(start: before, end: after),
              child: Center(
                child: LedgerRoleGlyph(
                  isOpen ? RawGlyph.expand : RawGlyph.chevronEnd,
                  isOpen ? LucideIcons.chevronDown : LucideIcons.chevronRight,
                  size: size,
                  color: _style.foregroundColor ?? _theme.textSecondary,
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
    final style = error == null ? _type(column) : _type(column).colored(t.over);
    final align = column.selectsRows ? Alignment.center : _sideOf(column);
    final own = widget.cellBuilder?.call(context, cell);
    Widget child = own != null
        ? DefaultTextStyle.merge(style: style, child: own)
        : switch (cell.value) {
            final bool yes when column.selectsRows => _box(
              value: yes,
              semanticLabel: column.label,
              onPressed: switch (cell.onChanged) {
                null => null,
                final change => () => change(!yes),
              },
            ),
            final bool yes when cell.onChanged != null => _check(
              isOn: yes,
              semanticLabel: column.label,
              onChanged: cell.onChanged!,
            ),
            true => Semantics(
              label: text,
              child: LedgerRoleGlyph(
                RawGlyph.check,
                LucideIcons.check,
                size: LedgerIconSize.i16,
                color: style.color,
              ),
            ),
            false => Semantics(label: text),
            _ => _said(text, style),
          };
    if (error != null) {
      // Numbers still end in a line.
      final sign = LedgerRoleGlyph(
        RawGlyph.error,
        LucideIcons.circleAlert,
        size: LedgerIconSize.i16,
        color: t.danger,
      );
      child = Row(
        spacing: LedgerSpacing.s8,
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
          : Color.alphaBlend(t.dangerSubtle, _paper),
      states: states,
      pinned: column.pinned,
      foot: error == null ? null : BorderSide(color: t.danger),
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
                ),
                Expanded(
                  child: Align(alignment: align, heightFactor: 1, child: child),
                ),
              ],
            ),
    );
    return error == null ? box : LedgerTooltip(message: error, child: box);
  }

  // A cell of a group's line, or of the line with the totals.
  Widget _summary(BuildContext context, RawDataGridSummary<R> summary) {
    final RawDataGridSummary(:column, :states, :label, :text) = summary;
    final t = _theme, words = RawWidgetsLocalizations.of(context);
    final isFoot = summary.groupedBy == null;
    // A sum that is wider than its column is smaller, never cut.
    Widget? total = text.isEmpty
        ? null
        : FittedBox(
            fit: BoxFit.scaleDown,
            child: _said(
              text,
              column.numeric ? _figures.medium : _words.semibold,
            ),
          );
    if (isFoot && total != null) total = ledgerClosedFigure(t, total);
    final line = label == null
        ? null
        : Row(
            spacing: LedgerSpacing.s8,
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
                      ),
                    Flexible(child: _said(label, _words.semibold)),
                  ],
                ),
              ),
              if (!isFoot)
                _said(
                  words.formatDecimal(summary.rowCount),
                  _style.textStyleOver(t.meta),
                  semanticsLabel: words.rowCountLabel(summary.rowCount),
                ),
              if (total != null) ...[const Spacer(), total],
            ],
          );
    final cell = _ground(
      fill: states.contains(WidgetState.selected)
          ? _fill(states)
          : isFoot
          ? _paper
          : states.contains(WidgetState.hovered)
          ? Color.lerp(t.surfaceAlt, t.textPrimary, .04)!
          : t.surfaceAlt,
      states: states,
      pinned: column.pinned,
      foot: isFoot ? BorderSide.none : null,
      // Over the line of the last row.
      rules: [
        if (isFoot)
          Positioned(
            left: 0,
            right: 0,
            top: -1,
            child: t.marks.rules.totals == LedgerTotalRule.none
                ? Container(height: 1, color: t.border)
                : ledgerTotalRule(t),
          ),
      ],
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

  double get _boxes => _finger ? 52 : 44;

  // A cell whose row isn't there yet. The bar stands still: dozens of them that
  // shimmered would draw all eyes.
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
              child: Container(
                height: MediaQuery.textScalerOf(context).scale(10),
                decoration: BoxDecoration(
                  color: Color.lerp(_paper, t.textPrimary, .09),
                  borderRadius: ledgerStep(t, RawCorner.extraSmall),
                ),
              ),
            ),
    );
  }

  // In place of the first row that couldn't be loaded, and as high.
  Widget _failure(BuildContext context, Object _, VoidCallback retry) {
    final t = _theme, words = RawWidgetsLocalizations.of(context);
    return Container(
      constraints: BoxConstraints(minHeight: _row),
      decoration: BoxDecoration(
        color: _paper,
        border: Border(bottom: BorderSide(color: _hairline)),
      ),
      padding: _sides + const EdgeInsets.symmetric(vertical: LedgerSpacing.s2),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: Wrap(
          spacing: LedgerSpacing.s16,
          runSpacing: LedgerSpacing.s8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: LedgerSpacing.s8,
              children: [
                LedgerRoleGlyph(
                  RawGlyph.error,
                  LucideIcons.circleAlert,
                  size: LedgerIconSize.i16,
                  color: t.danger,
                ),
                Flexible(child: Text(words.searchFailedMessage, style: _words)),
              ],
            ),
            LedgerButton(
              Text(words.retryButtonLabel),
              size: LedgerButtonSize.small,
              onPressed: retry,
            ),
          ],
        ),
      ),
    );
  }

  // A slip of paper over the cell, ruled twice as a field is. The words stand where
  // they do in the cell. Several lines and what is wrong go over the rows below.
  Widget _editor(BuildContext context, RawDataGridEditor<R> editor) {
    final t = _theme, error = editor.errorText, column = editor.column;
    final ink = error == null ? t.headRule : t.danger;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        boxShadow: t.menuShadow,
        border: Border(bottom: BorderSide(color: ink, width: 1.5)),
      ),
      child: Stack(
        children: [
          Padding(
            padding: _sides,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(minHeight: _row),
                  child: Align(
                    heightFactor: 1,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: LedgerSpacing.s4,
                      ),
                      child: ledgerCapCenter(
                        _type(column),
                        DefaultTextStyle.merge(
                          style: _type(column),
                          child: editor.field,
                        ),
                      ),
                    ),
                  ),
                ),
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: LedgerSpacing.s10),
                    child: Text(
                      error,
                      textAlign: column.numeric ? TextAlign.end : null,
                      style: t.bodySmall.sized(12).line(16).colored(t.over),
                    ),
                  ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: LedgerChromeMetrics.focusGap,
            height: 1,
            child: IgnorePointer(child: ColoredBox(color: ink)),
          ),
        ],
      ),
    );
  }

  void _say(RawDataGridMessage message) {
    final isLoading = message.kind == RawDataGridMessageKind.loading;
    // Without a [LedgerHost] the first toast can't be closed again.
    if (isLoading && RawToaster.maybeOf(context) == null) return;
    final shown = LedgerToast.show(
      context,
      message.text,
      icon: Icon(switch (message.kind) {
        RawDataGridMessageKind.loading => LucideIcons.hourglass,
        RawDataGridMessageKind.success => LucideIcons.check,
        RawDataGridMessageKind.info => LucideIcons.copy,
        RawDataGridMessageKind.warning ||
        RawDataGridMessageKind.error => LucideIcons.circleAlert,
      }),
      actionLabel: message.actionLabel,
      onActionPressed: message.onAction,
      duration: isLoading ? const Duration(seconds: 30) : null,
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
        ? Container(width: 1.5, color: _theme.textPrimary)
        : _finger
        ? Container(
            width: 1.5,
            height: 20,
            margin: const EdgeInsetsDirectional.only(end: LedgerSpacing.s4),
            color: _theme.textFaint,
          )
        : null,
  );

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final t = _theme = context.ledgerTheme;
    _style = LedgerStyleOf([widget.style, t.components.dataTable], const {});
    _isLeft = Directionality.of(context) == TextDirection.ltr;
    final ink = _style.foregroundColor ?? t.textPrimary;
    _words = _style.textStyleIn(t.body, ink);
    _figures = _style.textStyleIn(
      t.amount.copyWith(fontWeight: FontWeight.w400),
      ink,
    );
    final room = _style.padding(Directionality.of(context));
    _sides = EdgeInsets.only(
      left: room?.left ?? LedgerSpacing.s12,
      right: room?.right ?? LedgerSpacing.s12,
    );
    final targets = RawTapTargets.of(context);
    _finger = targets.inputOn() == RawInput.touch;
    final line =
        MediaQuery.textScalerOf(context).scale(_words.fontSize!) *
        (_words.height ?? 1.5);
    _row = math
        .max(
          math.max(t.density.height(_rowHeight), line + 14),
          targets.sizeOn().height,
        )
        .roundToDouble();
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
      motion: LedgerMotion.of(context).base,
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
          padding:
              _sides + const EdgeInsets.symmetric(vertical: LedgerSpacing.s16),
          child: Text(text, style: _words.colored(t.textTertiary)),
        ),
      ),
      rangeBuilder: (context, states) => DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(
            color: states.contains(WidgetState.focused)
                ? t.textPrimary
                : t.textFaint,
            width: 1.5,
          ),
        ),
      ),
      handleBuilder: (context) => Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          color: t.textPrimary,
          shape: BoxShape.circle,
          border: Border.all(color: _paper, width: 2),
        ),
      ),
      onRowsChanged: widget.onRowsChanged,
      onMessage: _say,
      editorBuilder: _editor,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
    );
    return ConstrainedBox(
      constraints: _style.sized(const BoxConstraints()),
      child: RawDataGridMenu<R>(
        controller: controller,
        isEditable: widget.onRowsChanged != null || controller.savesChanges,
        semanticLabel: widget.semanticLabel,
        motion: LedgerMotion.of(context).fast,
        itemBuilder: _menuRow,
        // With the line of the next row it is a double one.
        dividerBuilder: (context) => Container(
          height: 4,
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: t.hairline)),
          ),
        ),
        surfaceBuilder: (context, info, rows) => FadeTransition(
          opacity: info.animation,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: 180,
              maxWidth: 300,
              maxHeight: info.maxSize.height,
            ),
            child: IntrinsicWidth(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: t.surface,
                  borderRadius: ledgerStep(t, RawCorner.medium),
                  boxShadow: t.menuShadow,
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    vertical: LedgerSpacing.s6,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: rows,
                  ),
                ),
              ),
            ),
          ),
        ),
        builder: (context, chooseColumns) => DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            border: Border.all(color: _hairline),
            borderRadius: ledgerGivesCorners(_style)
                ? ledgerRadius(t, _style, RawCorner.none)
                : null,
          ),
          child: grid(context, chooseColumns),
        ),
      ),
    );
  }

  // As a row of a [LedgerMenu].
  Widget _menuRow(
    BuildContext context,
    RawMenuEntry item,
    List<RawMenuEntry> items,
    Set<WidgetState> states,
  ) {
    final t = _theme, checked = item.checked;
    // In pencil where it can't be pressed.
    final isOff = states.contains(WidgetState.disabled);
    final ink = isOff ? t.textTertiary : t.textPrimary;
    return Container(
      constraints: BoxConstraints(minHeight: _finger ? 46 : 36),
      padding: const EdgeInsets.symmetric(horizontal: LedgerSpacing.s16),
      foregroundDecoration: items.first == item
          ? null
          : BoxDecoration(
              border: Border(top: BorderSide(color: t.hairline)),
            ),
      child: Row(
        spacing: LedgerSpacing.s12,
        children: [
          if (items.any((item) => item.checked != null))
            SizedBox(
              width: 18,
              child: checked ?? false
                  ? LedgerRoleGlyph(
                      RawGlyph.check,
                      LucideIcons.check,
                      size: LedgerIconSize.i16,
                      color: isOff ? ink : t.accent,
                    )
                  : null,
            ),
          Expanded(
            child: ledgerCapCenter(
              t.rowTitle,
              LedgerOptionLabel(
                Text(item.label),
                states: states,
                style: t.rowTitle.colored(ink),
              ),
            ),
          ),
          if (item.shortcut case final keys?) Text(keys, style: t.meta),
        ],
      ),
    );
  }

  static const double _rowHeight = 44;
}
