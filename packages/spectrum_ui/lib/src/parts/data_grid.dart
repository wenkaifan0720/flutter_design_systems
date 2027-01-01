import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/colors.dart';
import '../theme/scale.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'choices.dart';
import 'common.dart';
import 'menu.dart';
import 'opening.dart';
import 'table.dart';
import 'toast.dart';
import 'tooltip.dart';

/// A table of thousands of rows that scrolls down under its headings and
/// sideways. For some dozens of rows use a [SpectrumDataTable].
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
/// SpectrumDataGrid<({String task, double hours})>(
///   controller: entries,
///   semanticLabel: 'Time entries',
/// )
/// ```
///
/// {@category Data}
class SpectrumDataGrid<R extends Object> extends StatefulWidget {
  /// A grid of the rows in [controller].
  const SpectrumDataGrid({
    super.key,
    required this.controller,
    this.semanticLabel,
    this.layout = const RawTableLayout(),
    this.onLayoutChanged,
    this.onRowsChanged,
    this.cellBuilder,
    this.density = SpectrumTableDensity.regular,
    this.quiet = false,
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

  /// Builds a cell in place of its text, such as a [SpectrumBadge]; return null for a
  /// cell with its text. A yes or no shows a check mark without it, or a
  /// checkbox where people can change it.
  final Widget? Function(BuildContext context, RawDataGridCell<R> cell)?
  cellBuilder;

  /// The height of the rows.
  final SpectrumTableDensity density;

  /// Whether it has no border at the sides.
  final bool quiet;

  /// The focus of the grid; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it comes, if nothing else has it.
  final bool autofocus;

  /// Its style, over [SpectrumThemeData.tableStyle]. `foregroundColor` and
  /// `textStyle` don't change the titles of the columns. `padding` is that of a
  /// cell, of which only the sides count.
  ///
  /// Doesn't use `iconColor`, `iconSize` and `mouseCursor`.
  final SpectrumStyle? style;

  @override
  State<SpectrumDataGrid<R>> createState() => _SpectrumDataGridState<R>();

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
      ..add(EnumProperty<SpectrumTableDensity>('density', density))
      ..add(FlagProperty('quiet', value: quiet, ifTrue: 'quiet'))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

class _SpectrumDataGridState<R extends Object>
    extends State<SpectrumDataGrid<R>> {
  // One menu for the cells, and for the columns while [_choices] has some.
  final _menu = MenuController();
  final _area = GlobalKey();
  List<RawMenuEntry>? _choices;

  // The grid at rest, for what all cells share.
  late SpectrumPart _part;
  late TextStyle _words, _strong;
  late EdgeInsets _sides;
  late Color _line;
  late bool _isLeft;
  late double _row, _head;
  // Whether a finger needs more room, and to see what it drags.
  late bool _finger;

  SpectrumColors get _colors => _part.colors;

  // The column of the checkboxes, and where the box is in it.
  double get _boxes => _part.isMedium ? 40 : 52;
  static const double _boxStart = 16;

  // The corners of what is drawn inside the border of the table.
  BorderRadius get _corners =>
      BorderRadius.circular(math.max(0, _part.corners.control * .75 - 1));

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
    final c = _colors;
    final isMoved = states.contains(WidgetState.dragged);
    BorderSide side(Color? color) =>
        color == null ? BorderSide.none : BorderSide(color: color);
    final moved = isMoved ? c.gray[500] : null;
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
        decoration: BoxDecoration(
          border: Border.all(color: frame, width: 2),
          borderRadius: _corners,
        ),
        child: box,
      );
    }
    return box;
  }

  AlignmentGeometry _sideOf(RawDataGridColumn<R> column) => column.numeric
      ? AlignmentDirectional.centerEnd
      : AlignmentDirectional.centerStart;

  Widget _heading(BuildContext context, RawDataGridHeading<R> heading) {
    final RawDataGridHeading(:column, :sort, :states) = heading;
    final c = _colors;
    final isMoved = states.contains(WidgetState.dragged),
        over =
            !isMoved &&
            (states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.pressed));
    final canSize = widget.onLayoutChanged != null && column.resizable;
    final ink = over && column.sortable ? c.heading : c.body;
    // The arrow may go into the space beside the words, so that they stay whole
    // for longer in a narrow column.
    final numeric = column.numeric, least = math.min(_start, 4.0);
    return _ground(
      fill: c.gray[75],
      states: states,
      pinned: column.pinned,
      line: _line,
      frame: states.contains(WidgetState.focused) ? c.focus : null,
      // Where people can drag it.
      end: over && canSize && !_finger ? c.gray[300] : null,
      alignment: column.selectsRows
          ? AlignmentDirectional.centerStart
          : _sideOf(column),
      padding: column.selectsRows
          ? null
          : EdgeInsetsDirectional.only(
              start: numeric ? least : _start,
              end: numeric ? _end : math.min(_end, 4),
            ),
      child: column.selectsRows
          ? _selectAll(heading)
          : DefaultTextStyle(
              style: _strong.copyWith(color: ink),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  if (sort != null)
                    SpectrumIcon(
                      sort == RawSortDirection.ascending
                          ? SpectrumIcons.sortUp
                          : SpectrumIcons.sortDown,
                      size: _part.px(16),
                      color: ink,
                    ),
                  Flexible(
                    child:
                        column.labelWidget ??
                        Text(
                          column.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                  ),
                ],
              ),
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

  // A checkbox that takes no keyboard, with room round it to press. It starts
  // where the texts do, or after [_boxStart] when it selects rows.
  Widget _box({
    required bool? value,
    required ValueChanged<bool?>? onChanged,
    String? semanticLabel,
    bool selects = true,
  }) {
    final side = _part.box,
        room = _finger ? math.max(side, 48.0) : 24.0,
        shift = (selects ? _boxStart : 0) - (room - side) / 2;
    return Transform.translate(
      offset: Offset(_isLeft ? shift : -shift, 0),
      child: RawTapTargetScope(
        targets: RawTapTargets(
          touch: Size.square(room),
          pointer: Size.square(room),
        ),
        child: ExcludeFocus(
          child: SpectrumCheckbox(
            value: value,
            tristate: value == null,
            semanticLabel: semanticLabel,
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }

  TextStyle _type(RawDataGridColumn<R> column, TextStyle style) =>
      column.numeric
      ? style.copyWith(fontFeatures: const [FontFeature.tabularFigures()])
      : style;

  // The background of a chosen cell.
  Color _chosen(Color under) =>
      Color.lerp(under, _colors.accent[900], _colors.isDark ? .16 : .1)!;

  // The background of a row.
  Color _fill(Set<WidgetState> states, {bool isRowSelected = false}) {
    final c = _colors, over = states.contains(WidgetState.hovered);
    final page = _part.look.backgroundColor ?? c.gray[25];
    final own = switch ((isRowSelected, over)) {
      (true, true) => Color.lerp(page, c.gray[900], .1)!,
      (true, false) || (false, true) => Color.lerp(page, c.gray[900], .07)!,
      _ => page,
    };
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
    final mark = MediaQuery.textScalerOf(context).scale(_part.px(10)),
        step = _part.px(16);
    // The space before the mark, and what there is before the words.
    final (before, whole) = switch (depth) {
      _ when !underBoxes => (
        _start + 8 - mark / 2 + step * depth,
        _start + 28 + step * depth,
      ),
      0 => (_boxStart + (_part.box - mark) / 2, _boxes + _start),
      _ => (
        _boxes + _start + 8 - mark / 2 + step * (depth - 1),
        _boxes + _start + 28 + step * (depth - 1),
      ),
    };
    if (onTap == null) return SizedBox(width: whole);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: before,
          end: math.max(0, whole - before - mark),
        ),
        child: Center(
          widthFactor: 1,
          child: AnimatedRotation(
            turns: isOpen ? (_isLeft ? .25 : -.25) : 0,
            duration: rawReduceMotionOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 150),
            curve: spectrumEase,
            child: Transform.flip(
              flipX: !_isLeft,
              child: SpectrumMark(
                SpectrumMarks.chevron100,
                width: _part.px(10),
                color: color,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _cell(BuildContext context, RawDataGridCell<R> cell) {
    final RawDataGridCell(:column, :states, :text, :depth, :isRowSelected) =
        cell;
    final c = _colors, error = cell.errorText;
    final align = _sideOf(column), over = states.contains(WidgetState.hovered);
    final ink = _part.ink(
      isRowSelected && over
          ? c.heading
          : isRowSelected || over || states.contains(WidgetState.focused)
          ? c.body
          : c.subdued,
    );
    final style = _type(column, _words.copyWith(color: ink));
    var child =
        widget.cellBuilder?.call(context, cell) ??
        switch (cell.value) {
          final bool yes when cell.onChanged != null => _box(
            value: yes,
            semanticLabel: column.label,
            onChanged: cell.onChanged,
            selects: column.selectsRows,
          ),
          true => SpectrumIcon(
            SpectrumIcons.checkmark,
            size: _part.line,
            color: ink,
            semanticLabel: text,
          ),
          false => Semantics(label: text),
          _ => Text(
            text,
            style: style,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        };
    if (error != null) {
      // Also for those who don't see the red. Numbers still end in a line.
      final sign = _alert();
      child = Row(
        spacing: 8,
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
          ? c.negative[900]
          : states.contains(WidgetState.focused)
          ? c.focus
          : null,
      alignment: column.selectsRows ? AlignmentDirectional.centerStart : align,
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
                  color: ink,
                ),
                Expanded(
                  child: Align(alignment: align, heightFactor: 1, child: child),
                ),
              ],
            ),
    );
    return error == null
        ? box
        : SpectrumTooltip(
            message: error,
            // Sooner than what a button is for.
            wait: const Duration(milliseconds: 500),
            child: box,
          );
  }

  Widget _alert() => SpectrumIcon(
    SpectrumIcons.alertTriangle,
    size: _part.px(16),
    color: _colors.negative[900],
  );

  // A cell of a group's line, or of the line with the totals.
  Widget _summary(BuildContext context, RawDataGridSummary<R> summary) {
    final RawDataGridSummary(:column, :states, :label, :text) = summary;
    final words = RawWidgetsLocalizations.of(context),
        c = _colors,
        isFoot = summary.groupedBy == null;
    Widget line(String text, TextStyle style, {String? semanticsLabel}) => Text(
      text,
      style: style,
      semanticsLabel: semanticsLabel,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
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
                  color: c.body,
                  underBoxes: column.selectsRows,
                ),
              Flexible(child: line(label, _strong)),
              if (!isFoot) ...[
                const SizedBox(width: 8),
                line(
                  words.formatDecimal(summary.rowCount),
                  _words,
                  semanticsLabel: words.rowCountLabel(summary.rowCount),
                ),
              ],
              if (total != null) ...[
                const SizedBox(width: 8),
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
          ? _chosen(c.gray[200])
          : c.gray[200],
      states: states,
      pinned: column.pinned,
      line: isFoot ? null : _line,
      frame: states.contains(WidgetState.focused) ? c.focus : null,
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
  // shimmer would draw all eyes.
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
              child: Container(
                height: MediaQuery.textScalerOf(context).scale(_part.em),
                decoration: BoxDecoration(
                  color: _colors.gray[100],
                  borderRadius: BorderRadius.circular(_part.corners.box),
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
      padding: _sides + const EdgeInsets.only(top: 3, bottom: 2),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: Wrap(
          spacing: 16,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                _alert(),
                Flexible(
                  child: Text(
                    words.searchFailedMessage,
                    style: _words.copyWith(color: _part.ink(_colors.body)),
                  ),
                ),
              ],
            ),
            SpectrumButton(
              onPressed: retry,
              variant: SpectrumButtonVariant.secondary,
              size: SpectrumSize.s,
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
    final c = _colors, error = editor.errorText, column = editor.column;
    return SpectrumSurface(
      face: SpectrumFace(
        fill: _fill(const {}),
        line: error == null ? c.heading : c.negative[1000],
        lineWidth: 2,
        corners: _corners,
        elevation: SpectrumElevation.elevated,
      ),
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
                    style: _type(
                      column,
                      _words.copyWith(color: _part.ink(c.body)),
                    ),
                    child: editor.field,
                  ),
                ),
              ),
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisAlignment: column.numeric
                      ? MainAxisAlignment.end
                      : MainAxisAlignment.start,
                  spacing: 8,
                  children: [
                    _alert(),
                    Flexible(
                      child: Text(
                        error,
                        style: _part.words.copyWith(color: c.negative[900]),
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

  // The messages of this grid, one in the place of the last.
  RawToastController? _message(
    String words,
    SpectrumToastVariant variant, {
    String? action,
    VoidCallback? onAction,
    Duration? duration,
  }) => RawToaster.maybeOf(context)?.show(
    RawToast(
      id: this,
      message: words,
      actionLabel: action,
      onAction: onAction,
      duration: duration ?? Duration(seconds: action == null ? 4 : 10),
      data: variant,
    ),
  );

  // Unless there is another by now.
  static void _takeAway(RawToastController? message) {
    if (message != null && !message.isReplaced) message.dismiss();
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
      SpectrumToastVariant.negative,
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
            SpectrumToastVariant.informative,
            duration: const Duration(seconds: 30),
          );
    final went = await fetch.result;
    if (!mounted) return;
    switch (went) {
      case RawDataGridFetchResult.done when fetch.copies:
        _message(words.copiedLabel, SpectrumToastVariant.positive);
      case RawDataGridFetchResult.done || RawDataGridFetchResult.cancelled:
        _takeAway(busy);
      case RawDataGridFetchResult.late:
        // The press on the button is what the browser asks for.
        _message(
          rows ?? words.loadingLabel,
          SpectrumToastVariant.informative,
          action: words.copyButtonLabel,
          onAction: fetch.again,
        );
      case RawDataGridFetchResult.failed:
        _message(
          words.searchFailedMessage,
          SpectrumToastVariant.negative,
          action: words.retryButtonLabel,
          onAction: fetch.again,
        );
      case RawDataGridFetchResult.tooMany:
        _message(
          words.rowLimitLabel(RawDataGridFetch.rowLimit),
          SpectrumToastVariant.negative,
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
    final items = _choices ?? _cellItems(context),
        label = widget.semanticLabel,
        columns = SpectrumMenuColumns.of(items);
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
        motion: spectrumOpeningMotion,
        onOpenChangeRequested: (request) {
          if (request.open) setState(() => _choices = null);
          return true;
        },
        itemBuilder: (context, entry, level, states) => SpectrumMenuRow.entry(
          entry,
          states: states,
          columns: columns,
          size: SpectrumSize.m,
        ),
        dividerBuilder: (context) =>
            const SpectrumMenuLine(size: SpectrumSize.m),
        surfaceBuilder: (context, info, rows) =>
            SpectrumMenuPiece(info: info, style: null, rows: rows),
        child: child,
      ),
    );
  }

  // The end of a heading, which people drag.
  Widget _edge(BuildContext context, Set<WidgetState> states) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: states.contains(WidgetState.dragged)
        ? Container(
            width: 2,
            color: _colors.informative[_colors.isDark ? 700 : 900],
          )
        : _finger
        ? Container(
            width: 2,
            height: 20,
            margin: const EdgeInsetsDirectional.only(end: 4),
            decoration: ShapeDecoration(
              shape: const StadiumBorder(),
              color: _colors.gray[300],
            ),
          )
        : null,
  );

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller,
        words = RawWidgetsLocalizations.of(context);
    final part = _part = SpectrumPart(context, [
      widget.style,
      SpectrumTheme.of(context).tableStyle,
    ], const {});
    final c = part.colors, scaler = MediaQuery.textScalerOf(context);
    _isLeft = part.direction == TextDirection.ltr;
    _line = c.gray[300];
    _words = part.text(part.words, part.ink(c.subdued));
    _strong = spectrumWeight(part.words, 700).copyWith(color: c.body);
    _sides = part
        .padding(const EdgeInsets.symmetric(horizontal: 16))
        .copyWith(top: 0, bottom: 0);
    final targets = RawTapTargets.of(context);
    _finger = targets.inputOn() == RawInput.touch;
    final grown = math.max(0, scaler.scale(part.line) - part.line);
    double high(double own) =>
        math.max((own + grown).roundToDouble(), targets.sizeOn().height);
    _row = high(
      part.look.minimumSize?.height ?? part.px(widget.density.height),
    );
    _head = high(part.px(32));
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
      motion: const RawMotion.timed(
        duration: Duration(milliseconds: 200),
        curve: spectrumEase,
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
                    // As square as the cells, whose colour it goes round.
                    border: Border.all(
                      color: isFocused ? c.focus : c.gray[500],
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
          color: c.focus,
          border: Border.all(color: c.gray[25], width: 2),
        ),
      ),
      onRowsChanged: widget.onRowsChanged,
      onLeftOut: (count) => _message(
        words.valuesLeftOutLabel(count),
        SpectrumToastVariant.negative,
      ),
      onFetch: (fetch) => unawaited(_fetching(fetch)),
      onRefused: _refused,
      editorBuilder: _editor,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
    );
    return SpectrumTableFrame(
      part: part,
      quiet: widget.quiet,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          _withMenu(context, grid),
          // Over the headings, which have no border above them then.
          if (widget.quiet)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 1,
              child: ColoredBox(color: _line),
            ),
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
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            controller.rows.isEmpty
                                ? words.noDataLabel
                                : words.noResultsLabel,
                            textAlign: TextAlign.center,
                            style: _words.copyWith(color: part.ink(c.body)),
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
