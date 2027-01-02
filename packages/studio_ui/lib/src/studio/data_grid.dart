/// A table of thousands of rows that people arrange, copy from and type in.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'choices.dart';
import 'component_themes.dart';
import 'glyphs.dart';
import 'overlays.dart';
import 'parts/wedge.dart';
import 'popovers.dart';
import 'select.dart';
import 'surface.dart';
import 'theme.dart';

/// A table of thousands of rows that scrolls down under its headings and
/// sideways. For some dozens of rows use a [StudioDataTable].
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
/// StudioDataGrid<({String take, double length})>(
///   controller: takes,
///   semanticLabel: 'Takes',
/// )
/// ```
///
/// {@category Lists and data}
class StudioDataGrid<R extends Object> extends StatefulWidget {
  /// A grid of the rows in [controller].
  const StudioDataGrid({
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

  /// Builds a cell in place of its text, such as a [StudioTag]; return null for
  /// a cell with its text. A yes or no shows a check mark without it, or a
  /// [StudioCheckbox] where people can change it.
  final Widget? Function(BuildContext context, RawDataGridCell<R> cell)?
  cellBuilder;

  /// The focus of the grid; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it comes, if nothing else has it.
  final bool autofocus;

  /// Its style, over [StudioComponentThemes.dataTable]. `padding` is that of a
  /// cell, of which it uses the sides.
  ///
  /// Doesn't use `iconColor` and `iconSize`.
  final StudioStyle? style;

  @override
  State<StudioDataGrid<R>> createState() => _StudioDataGridState<R>();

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
        DiagnosticsProperty<StudioStyle>('style', style, defaultValue: null),
      );
  }
}

class _StudioDataGridState<R extends Object> extends State<StudioDataGrid<R>> {
  late StudioThemeData _theme;
  late RawStyleOf _style;
  late TextStyle _words;
  late EdgeInsets _sides;
  late bool _isLeft;
  late double _row;
  // Whether a finger needs more room, and to see what it drags.
  late bool _finger;

  // How much further in each level of a tree and of groups is.
  static const double _indent = StudioSpacing.regular;

  StudioColors get _colors => _theme.colors;

  // The glass that all rows lie on.
  Color get _glass => _style.backgroundColor ?? _colors.display;

  // The glass under the pointer.
  Color get _sunk => Color.lerp(_glass, _colors.onDisplay, .07)!;

  // What a selection lights.
  Color get _lit => Color.alphaBlend(
    _colors.indicator.withValues(
      alpha: _colors.brightness == Brightness.dark ? .16 : .24,
    ),
    _glass,
  );

  double get _start => _isLeft ? _sides.left : _sides.right;
  double get _end => _isLeft ? _sides.right : _sides.left;

  TextStyle get _strong => _words.copyWith(fontWeight: FontWeight.w600);

  // A cell's background with its lines. One with the focus is a slot in the glass,
  // lit at its edge.
  Widget _ground({
    required Color fill,
    required Set<WidgetState> states,
    RawDataGridPin? pinned,
    BorderSide end = BorderSide.none,
    bool isWrong = false,
    bool isFoot = false,
    AlignmentGeometry alignment = Alignment.center,
    EdgeInsetsGeometry padding = EdgeInsets.zero,
    Widget? child,
  }) {
    final c = _colors;
    final isMoved = states.contains(WidgetState.dragged),
        isFocused = states.contains(WidgetState.focused);
    final moved = BorderSide(color: c.onDisplayMuted);
    final under = states.contains(WidgetState.scrolledUnder)
        ? BorderSide(color: c.onDisplayMuted.withValues(alpha: .5))
        : BorderSide.none;
    Widget content = Padding(
      padding: padding,
      child: Align(alignment: alignment, child: child),
    );
    if (isFocused || isWrong) {
      content = StudioSurface(
        decoration: StudioDecoration(
          fill: fill,
          fillLow: fill,
          depth: StudioDepth.sunk,
          radius: _theme.radiusSmall,
          recessGlow: c.danger.withValues(alpha: isWrong ? .5 : 0),
          focus: isFocused ? c.focusRing : const Color(0x00000000),
        ),
        child: content,
      );
      // The light stays in the slot: the cells after it would cover half of it.
      content = ClipRRect(
        borderRadius: BorderRadius.circular(_theme.radiusSmall),
        child: content,
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        // Above the totals, over the line of the last row.
        boxShadow: isFoot
            ? [BoxShadow(color: c.groove, offset: const Offset(0, -1))]
            : null,
        border: BorderDirectional(
          bottom: isFoot ? BorderSide.none : BorderSide(color: c.displayLine),
          start: isMoved
              ? moved
              : pinned == RawDataGridPin.end
              ? under
              : BorderSide.none,
          end: isMoved
              ? moved
              : pinned == RawDataGridPin.start && end == BorderSide.none
              ? under
              : end,
        ),
      ),
      child: content,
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
    final c = _colors;
    final isOver =
        !states.contains(WidgetState.dragged) &&
        (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed));
    final glyph = switch (sort) {
      _ when !column.sortable || sort == null && !isOver => null,
      RawSortDirection.ascending => RawGlyph.sortAscending,
      RawSortDirection.descending => RawGlyph.sortDescending,
      null => RawGlyph.sortable,
    };
    return _ground(
      fill: isOver || states.contains(WidgetState.dragged) ? _sunk : _glass,
      states: states,
      pinned: column.pinned,
      // Where people can drag it.
      end:
          isOver &&
              !_finger &&
              widget.onLayoutChanged != null &&
              column.resizable
          ? BorderSide(color: c.onDisplayMuted)
          : BorderSide.none,
      alignment: column.selectsRows ? Alignment.center : _sideOf(column),
      padding: column.selectsRows ? EdgeInsets.zero : _sides,
      child: column.selectsRows
          ? _selectAll(heading)
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: StudioSpacing.tight,
              children: [
                Flexible(
                  child: StudioLegend(
                    column.labelWidget ?? Text(column.label),
                    color: sort == null ? c.onDisplayMuted : c.onDisplay,
                  ),
                ),
                if (glyph != null)
                  StudioGlyph(
                    glyph,
                    size: StudioIconSizes.small,
                    color: sort == null ? c.onDisplayMuted : c.litLegend,
                  ),
              ],
            ),
    );
  }

  Widget? _selectAll(RawDataGridHeading<R> heading) =>
      switch (heading.selection) {
        null => null,
        final selection => _lamp(
          isOn: selection == RawDataTableSelection.all,
          isMixed: selection == RawDataTableSelection.some,
          onPressed: heading.onSelectAll,
        ),
      };

  // The light of a selected row, as in a [StudioDataTable]. The whole cell takes a
  // press.
  Widget _lamp({
    required bool isOn,
    bool isMixed = false,
    required VoidCallback? onPressed,
    String? semanticLabel,
  }) => ExcludeFocus(
    child: RawButton(
      onPressed: onPressed,
      role: RawButtonRole.checkbox,
      checked: isOn,
      mixed: isMixed,
      semanticLabel: semanticLabel,
      builder: (context, states, _) => SizedBox.expand(
        child: Center(
          child: isMixed
              ? Container(width: 8, height: 2, color: _colors.indicator)
              : StudioLamp(on: isOn, size: 8),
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
    final room = Size.square(_finger ? 44 : StudioCheckbox.size),
        shift = (StudioCheckbox.size - room.width) / 2;
    return Transform.translate(
      offset: Offset(_isLeft ? shift : -shift, 0),
      child: RawTapTargetScope(
        targets: RawTapTargets(touch: room, pointer: room),
        child: ExcludeFocus(
          child: StudioCheckbox(
            value: isOn,
            semanticLabel: semanticLabel,
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }

  Color _fill(Set<WidgetState> states, {bool isRowSelected = false}) {
    final over = states.contains(WidgetState.hovered);
    return isRowSelected || states.contains(WidgetState.selected)
        ? (over ? Color.lerp(_lit, _colors.onDisplay, .05)! : _lit)
        : over
        ? _sunk
        : _glass;
  }

  // The wedge that opens a group or a row of a tree, with the space before it. A row
  // that holds nothing keeps the space, so that all names stand in a line.
  Widget _opener({
    required int depth,
    required bool isOpen,
    required VoidCallback? onTap,
  }) {
    final size = MediaQuery.textScalerOf(context).scale(StudioIconSizes.small),
        before = _start + _indent * depth,
        // A finger has 40 before the name.
        after = _finger
            ? math.max(StudioSpacing.regular, 40 - _start - size)
            : StudioSpacing.small;
    final wedge = SizedBox(
      width: before + size + after,
      height: double.infinity,
      child: onTap == null
          ? null
          : Padding(
              padding: EdgeInsetsDirectional.only(start: before, end: after),
              child: Center(
                child: StudioWedge(isOpen: isOpen, size: size),
              ),
            ),
    );
    return onTap == null
        ? wedge
        : GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: onTap,
            child: wedge,
          );
  }

  Widget _cell(BuildContext context, RawDataGridCell<R> cell) {
    final RawDataGridCell(:column, :states, :text, :depth) = cell;
    final c = _colors, error = cell.errorText;
    final style = _type(
      column,
      _words.copyWith(
        color: error == null ? null : c.dangerLegend,
        fontWeight: cell.isRowSelected ? FontWeight.w600 : null,
      ),
    );
    final align = column.selectsRows ? Alignment.center : _sideOf(column);
    final own = widget.cellBuilder?.call(context, cell);
    Widget child = own != null
        ? DefaultTextStyle.merge(style: style, child: own)
        : switch (cell.value) {
            final bool yes when column.selectsRows => _lamp(
              isOn: yes,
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
              child: StudioGlyph(
                RawGlyph.check,
                size: StudioIconSizes.medium,
                color: c.litLegend,
              ),
            ),
            false => Semantics(label: text),
            _ => _said(text, style),
          };
    if (error != null) {
      // The red light of a fault. Numbers still end in a line.
      final light = StudioLamp(on: true, color: c.danger, size: 8);
      child = Row(
        spacing: StudioSpacing.small,
        children: [
          if (column.numeric) light,
          Expanded(
            child: Align(alignment: align, heightFactor: 1, child: child),
          ),
          if (!column.numeric) light,
        ],
      );
    }
    final box = _ground(
      fill: _fill(states, isRowSelected: cell.isRowSelected),
      states: states,
      pinned: column.pinned,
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
                  onTap: cell.onToggle,
                ),
                Expanded(
                  child: Align(alignment: align, heightFactor: 1, child: child),
                ),
              ],
            ),
    );
    return error == null ? box : StudioTooltip(message: error, child: box);
  }

  // A cell of a group's line, or of the line with the totals: a readout.
  Widget _summary(BuildContext context, RawDataGridSummary<R> summary) {
    final RawDataGridSummary(:column, :states, :label, :text) = summary;
    final c = _colors, words = RawWidgetsLocalizations.of(context);
    final isFoot = summary.groupedBy == null;
    final name = isFoot ? _strong.copyWith(color: c.onReadout) : _strong;
    final sum = isFoot
        ? _strong.copyWith(
            color: c.readoutLit,
            shadows: c.readoutGlow(c.readoutLit),
          )
        : _strong;
    // A sum that is wider than its column is smaller, never cut.
    final total = text.isEmpty
        ? null
        : FittedBox(
            fit: BoxFit.scaleDown,
            child: _said(text, _type(column, sum)),
          );
    final line = label == null
        ? null
        : Row(
            spacing: StudioSpacing.small,
            children: [
              Flexible(
                child: Row(
                  children: [
                    if (isFoot)
                      // In a line with the names, not with the lights before them.
                      SizedBox(
                        width: _start + (column.selectsRows ? _lamps : 0),
                      )
                    else
                      _opener(
                        depth: summary.depth,
                        isOpen: summary.isOpen,
                        onTap: summary.onToggle,
                      ),
                    Flexible(child: _said(label, name)),
                  ],
                ),
              ),
              if (!isFoot)
                _said(
                  words.formatDecimal(summary.rowCount),
                  _words.copyWith(color: c.onDisplayMuted),
                  semanticsLabel: words.rowCountLabel(summary.rowCount),
                ),
              if (total != null) ...[const Spacer(), total],
            ],
          );
    final cell = _ground(
      fill: isFoot
          ? c.readout
          : states.contains(WidgetState.selected)
          ? _fill(states)
          : states.contains(WidgetState.hovered)
          ? Color.lerp(_glass, c.onDisplay, .11)!
          : Color.lerp(_glass, c.onDisplay, .05)!,
      states: states,
      pinned: column.pinned,
      isFoot: isFoot,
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

  double get _lamps => _finger ? 52 : 40;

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
                  color: Color.lerp(_glass, _colors.onDisplay, .12),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
    );
  }

  // In place of the first row that couldn't be loaded, and as high.
  Widget _failure(BuildContext context, Object _, VoidCallback retry) {
    final c = _colors, words = RawWidgetsLocalizations.of(context);
    return Container(
      constraints: BoxConstraints(minHeight: _row),
      decoration: BoxDecoration(
        color: _glass,
        border: Border(bottom: BorderSide(color: c.displayLine)),
      ),
      padding:
          _sides + const EdgeInsets.symmetric(vertical: StudioSpacing.small),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: Wrap(
          spacing: StudioSpacing.regular,
          runSpacing: StudioSpacing.small,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: StudioSpacing.small,
              children: [
                StudioLamp(on: true, color: c.danger),
                Flexible(child: Text(words.searchFailedMessage, style: _words)),
              ],
            ),
            StudioButton(Text(words.retryButtonLabel), onPressed: retry),
          ],
        ),
      ),
    );
  }

  // A well in the cell, as a field. The words stand where they do in the cell.
  // Several lines and what is wrong go over the rows below.
  Widget _editor(BuildContext context, RawDataGridEditor<R> editor) {
    final c = _colors, error = editor.errorText, column = editor.column;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _glass,
        boxShadow: error == null
            ? null
            : [
                BoxShadow(
                  color: c.shadow.withValues(alpha: .3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: StudioSurface(
        decoration: c.displayDecoration.copyWith(
          fill: c.brightness == Brightness.dark ? c.readout : c.key,
          fillLow: c.brightness == Brightness.dark ? c.readoutLow : c.key,
          radius: _theme.radiusSmall,
          recessGlow: c.danger.withValues(alpha: error == null ? 0 : .85),
          focus: c.focusRing,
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
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: StudioSpacing.tight,
                    ),
                    child: DefaultTextStyle.merge(
                      style: _type(column, _words),
                      child: editor.field,
                    ),
                  ),
                ),
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: StudioSpacing.small),
                  child: Text(
                    error,
                    textAlign: column.numeric ? TextAlign.end : null,
                    style: _theme.textTheme.secondary.copyWith(
                      color: c.dangerLegend,
                    ),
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
    final shown = showStudioToast(
      context,
      message.text,
      actionLabel: message.actionLabel,
      onAction: message.onAction,
      duration: message.kind == RawDataGridMessageKind.loading
          ? const Duration(seconds: 30)
          : const Duration(seconds: 4),
    );
    unawaited(
      message.done?.then((_) {
        if (!shown.isReplaced) shown.dismiss();
      }),
    );
  }

  // The end of a heading, which people drag.
  Widget _edge(BuildContext context, Set<WidgetState> states) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: states.contains(WidgetState.dragged)
        ? Container(
            width: 2,
            decoration: BoxDecoration(
              color: _colors.indicator,
              boxShadow: [BoxShadow(color: _colors.glow, blurRadius: 4)],
            ),
          )
        : _finger
        ? Container(
            width: 2,
            height: 20,
            margin: const EdgeInsetsDirectional.only(end: StudioSpacing.tight),
            color: _colors.onDisplayMuted,
          )
        : null,
  );

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    _theme = StudioTheme.of(context);
    final c = _colors;
    _style = RawStyleOf([widget.style, _theme.components.dataTable], const {});
    _isLeft = Directionality.of(context) == TextDirection.ltr;
    _words = _style
        .text(_theme.textTheme.body)
        .copyWith(color: _style.foregroundColor ?? c.onDisplay);
    final room = _style.padding(Directionality.of(context));
    _sides = EdgeInsets.only(
      left: room?.left ?? StudioSpacing.medium,
      right: room?.right ?? StudioSpacing.medium,
    );
    final targets = RawTapTargets.of(context);
    _finger = targets.inputOn() == RawInput.touch;
    final line =
        MediaQuery.textScalerOf(context).scale(_words.fontSize!) *
        (_words.height ?? 1.4);
    _row = math
        .max(
          math.max(_theme.density.height(_rowHeight), line + 16),
          targets.sizeOn().height,
        )
        .roundToDouble();
    final overlay = _theme.motion.overlay;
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
      motion: _theme.motion.move,
      selectionExtent: _lamps,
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
              _sides +
              const EdgeInsets.symmetric(vertical: StudioSpacing.regular),
          child: Text(text, style: _words.copyWith(color: c.onDisplayMuted)),
        ),
      ),
      rangeBuilder: (context, states) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_theme.radiusSmall),
          border: Border.all(
            color: states.contains(WidgetState.focused)
                ? c.litLegend
                : c.onDisplayMuted,
            width: 1.5,
          ),
        ),
      ),
      // A cap of metal, as on a slider.
      handleBuilder: (context) => SizedBox.square(
        dimension: 18,
        child: StudioSurface(
          decoration: StudioDecoration(
            fill: c.cap,
            fillLow: c.capLow,
            depth: StudioDepth.raised,
            radius: 9,
            brushed: true,
          ),
        ),
      ),
      onRowsChanged: widget.onRowsChanged,
      onMessage: _say,
      editorBuilder: _editor,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
    );
    return ConstrainedBox(
      constraints: _style.box(Size.zero),
      child: RawDataGridMenu<R>(
        controller: controller,
        isEditable: widget.onRowsChanged != null || controller.savesChanges,
        semanticLabel: widget.semanticLabel,
        motion: RawMotion.spring(
          dampingRatio: overlay.dampingRatio,
          stiffness: overlay.stiffness,
        ),
        itemBuilder: (context, item, items, states) => StudioMenuRow(
          label: Text(item.label),
          states: states,
          trailing: item.shortcut == null ? null : Text(item.shortcut!),
          chosen: item.checked ?? false,
          showLamp: item.checked != null,
        ),
        dividerBuilder: (context) => Container(
          height: 1,
          margin: const EdgeInsets.symmetric(vertical: StudioSpacing.tight),
          color: c.displayLine,
        ),
        surfaceBuilder: (context, info, rows) => FadeTransition(
          opacity: info.animation,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: 200,
              maxWidth: 320,
              maxHeight: info.maxSize.height,
            ),
            child: IntrinsicWidth(
              child: StudioListBezel(
                padding: EdgeInsets.zero,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(StudioMetrics.recessInset),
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
        builder: (context, chooseColumns) => StudioSurface(
          decoration: _style.frameOn(
            c.displayDecoration.copyWith(
              radius: _theme.radiusDisplay,
              fill: _glass,
              fillLow: _glass,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(StudioMetrics.recessInset),
            child: RawClipRRect(
              borderRadius: BorderRadius.circular(
                math.max(0, _theme.radiusDisplay - StudioMetrics.recessInset),
              ),
              child: StudioGroundScope(
                ground: StudioGround.glass,
                child: grid(context, chooseColumns),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static const double _rowHeight = 40;
}
