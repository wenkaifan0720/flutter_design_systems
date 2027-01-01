import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'choices.dart';
import 'common.dart';
import 'dropdown.dart';
import 'empty.dart';
import 'list.dart';
import 'message.dart';
import 'opening.dart';
import 'popup.dart';
import 'table.dart';
import 'tooltip.dart';

/// A table of thousands of rows that scrolls down under its headings and
/// sideways. For some dozens of rows use an [AntDataTable].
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
/// AntDataGrid<({String task, double hours})>(
///   controller: entries,
///   semanticLabel: 'Time entries',
/// )
/// ```
///
/// {@category Data}
class AntDataGrid<R extends Object> extends StatefulWidget {
  /// A grid of the rows in [controller].
  const AntDataGrid({
    super.key,
    required this.controller,
    this.semanticLabel,
    this.layout = const RawTableLayout(),
    this.onLayoutChanged,
    this.onRowsChanged,
    this.cellBuilder,
    this.size,
    this.bordered = false,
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

  /// Builds a cell in place of its text, such as an [AntTag]; return null for a
  /// cell with its text. A yes or no shows a check mark without it, or a
  /// checkbox where people can change it.
  final Widget? Function(BuildContext context, RawDataGridCell<R> cell)?
  cellBuilder;

  /// The size of the cells. When null, it is [AntSize.small], to show many rows,
  /// or [AntSize.middle] on a phone.
  final AntSize? size;

  /// Whether there are lines between the columns and a border around the grid.
  final bool bordered;

  /// The focus of the grid; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it comes, if nothing else has it.
  final bool autofocus;

  /// Its style, over [AntThemeData.tableStyle]. `foregroundColor` and
  /// `textStyle` are for the rows, and `padding` is that of a cell.
  ///
  /// Doesn't use `iconColor`, `iconSize`, `minimumSize` and `mouseCursor`.
  final AntStyle? style;

  @override
  State<AntDataGrid<R>> createState() => _AntDataGridState<R>();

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
      ..add(EnumProperty<AntSize>('size', size, defaultValue: null))
      ..add(FlagProperty('bordered', value: bordered, ifTrue: 'bordered'))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _AntDataGridState<R extends Object> extends State<AntDataGrid<R>> {
  // One menu for the cells, and for the columns while [_choices] has some.
  final _menu = MenuController();
  final _area = GlobalKey();
  List<AntDropdownItem>? _choices;

  // For one line and the space over and under it.
  late AntTableLook _look;
  late double _row;
  // Whether a finger needs more room, and to see what it drags.
  late bool _finger;
  // How much room there is round the box of a checkbox.
  late double _inset;

  EdgeInsets get _sides =>
      EdgeInsets.only(left: _look.cell.left, right: _look.cell.right);

  bool get _isLeft => _look.part.direction == TextDirection.ltr;

  // How much further in each level of a tree and of groups is.
  static const double _indent = 15;

  double get _boxes => _finger ? 48 : 32;

  // A cell's ground, its line and, where others scroll away under it, a shadow
  // over those.
  Widget _ground({
    required Color fill,
    required Set<WidgetState> states,
    required RawDataGridPin? pinned,
    required bool isHead,
    bool isFoot = false,
    bool isSorted = false,
    AlignmentGeometry? alignment,
    EdgeInsetsGeometry? padding,
    Widget? child,
  }) {
    final c = _look.part.colors;
    final isMoved = states.contains(WidgetState.dragged);
    final side = BorderSide(color: c.border);
    final cell = Container(
      decoration: BoxDecoration(
        color: fill,
        // Above the totals, over the line of the last row.
        boxShadow: isFoot
            ? [BoxShadow(color: _look.line.color, offset: const Offset(0, -1))]
            : null,
        border: BorderDirectional(
          bottom: _look.line,
          start: isMoved ? side : BorderSide.none,
          end: isMoved ? side : BorderSide.none,
        ),
      ),
      alignment: alignment,
      // A border takes room, and the words stay where they are.
      padding: isMoved
          ? (padding ?? EdgeInsets.zero).subtract(
              const EdgeInsets.symmetric(horizontal: 1),
            )
          : padding,
      child: child,
    );
    final lined = _look.divided(
      isLast: isMoved || isSorted,
      isHead: isHead,
      cell,
    );
    if (pinned == null) return lined;
    return TweenAnimationBuilder<double>(
      tween: Tween(
        end: states.contains(WidgetState.scrolledUnder) && !isMoved ? 1 : 0,
      ),
      duration: rawReduceMotionOf(context) ? Duration.zero : antSlow,
      builder: (context, t, child) => CustomPaint(
        painter: t == 0
            ? null
            : _Beside(
                c.split.withValues(alpha: c.split.a * t),
                toRight: (pinned == RawDataGridPin.start) == _isLeft,
              ),
        child: child,
      ),
      child: lined,
    );
  }

  Widget _heading(BuildContext context, RawDataGridHeading<R> heading) {
    final RawDataGridHeading(:column, :sort, :states) = heading;
    final c = _look.part.colors;
    final isMoved = states.contains(WidgetState.dragged),
        over =
            column.sortable &&
            !isMoved &&
            (states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.pressed));
    final isDark = sort != null || over;
    final words = Text(
      column.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    final cell = _ground(
      fill: isDark
          ? Color.alphaBlend(c.fillSecondary, c.container)
          : _look.headFill,
      states: states,
      pinned: column.pinned,
      isHead: true,
      isSorted:
          isDark ||
          column.selectsRows ||
          // A finger has a grip there.
          _finger && widget.onLayoutChanged != null && column.resizable ||
          _isLast(context, column),
      alignment: column.selectsRows ? Alignment.center : null,
      padding: column.selectsRows ? null : _sides,
      child: column.selectsRows
          ? _selectAll(heading)
          : DefaultTextStyle(
              style: _look.head,
              child: Row(
                mainAxisAlignment: column.numeric
                    ? MainAxisAlignment.end
                    : MainAxisAlignment.spaceBetween,
                spacing: 4,
                children: [
                  Flexible(child: column.labelWidget ?? words),
                  if (column.sortable)
                    AntCarets(
                      sort: sort,
                      on: c.primary.base,
                      off: over ? c.textSecondary : c.textQuaternary,
                    ),
                ],
              ),
            ),
    );
    return AntSurface(
      face: AntFace(
        radius: 0,
        focus: states.contains(WidgetState.focused),
        focusGap: -3,
      ),
      child: cell,
    );
  }

  bool _isLast(BuildContext heading, RawDataGridColumn<R> column) =>
      RawTableColumns.choicesOf(heading)
          .where((choice) => choice.shown)
          .lastOrNull
          ?.column
          .id ==
      column.id;

  Widget? _selectAll(RawDataGridHeading<R> heading) =>
      switch (heading.selection) {
        null => null,
        final selection => ExcludeFocus(
          child: AntCheckbox(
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

  TextStyle _type(RawDataGridColumn<R> column) => column.numeric
      ? _look.words.copyWith(fontFeatures: const [FontFeature.tabularFigures()])
      : _look.words;

  Color _fill(
    Set<WidgetState> states, {
    bool isSorted = false,
    bool isWrong = false,
    bool isRow = true,
  }) {
    final c = _look.part.colors;
    final own = _look.part.look.backgroundColor ?? c.container;
    final over = states.contains(WidgetState.hovered);
    return Color.alphaBlend(
      isWrong
          ? (over ? c.error.bgHover : c.error.bg)
          : states.contains(WidgetState.selected)
          ? (over && isRow ? c.primary.bgHover : c.primary.bg)
          : over || isSorted
          ? c.fillQuaternary
          : c.fillQuaternary.withValues(alpha: 0),
      own,
    );
  }

  // The plus that opens a group or a row of a tree, with the space before it. A
  // row that holds nothing keeps the space, so that all names stand in a line.
  Widget _plus({
    required int depth,
    required bool isOpen,
    required VoidCallback? onTap,
  }) {
    final before = (_isLeft ? _sides.left : _sides.right) + _indent * depth;
    final after = _finger ? 16.0 : 8.0;
    return onTap == null
        ? SizedBox(width: before + 16 + after)
        : AntPlus(
            isOpen: isOpen,
            onTap: onTap,
            padding: EdgeInsetsDirectional.only(start: before, end: after),
          );
  }

  Widget _cell(BuildContext context, RawDataGridCell<R> cell) {
    final RawDataGridCell(:column, :states, :text, :depth) = cell;
    final c = _look.part.colors, error = cell.errorText;
    final align = column.numeric
        ? AlignmentDirectional.centerEnd
        : AlignmentDirectional.centerStart;
    final style = _type(column);
    var child =
        widget.cellBuilder?.call(context, cell) ??
        switch (cell.value) {
          final bool yes when cell.onChanged != null => Transform.translate(
            // The box under the heading, and not the room to press round it.
            offset: column.selectsRows
                ? Offset.zero
                : Offset(_inset * (_isLeft ? -1 : 1), 0),
            child: ExcludeFocus(
              child: AntCheckbox(
                value: yes,
                semanticLabel: column.label,
                onChanged: cell.onChanged,
              ),
            ),
          ),
          true => AntIcon(
            AntIcons.checkOutlined,
            size: 14,
            color: style.color,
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
      final sign = AntIcon(
        AntIcons.exclamationCircleFilled,
        size: 14,
        color: c.error.base,
      );
      child = Row(
        spacing: 4,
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
      fill: _fill(
        states,
        isSorted: column.id == widget.controller.sortColumn,
        isWrong: error != null,
        isRow: cell.isRowSelected,
      ),
      states: states,
      pinned: column.pinned,
      isHead: false,
      alignment: column.selectsRows
          ? Alignment.center
          : depth == null
          ? align
          : null,
      padding: column.selectsRows
          ? null
          : depth == null
          ? _sides
          : EdgeInsetsDirectional.only(
              end: _isLeft ? _sides.right : _sides.left,
            ),
      child: depth == null
          ? child
          : Row(
              children: [
                _plus(depth: depth, isOpen: cell.isOpen, onTap: cell.onToggle),
                Expanded(
                  child: Align(alignment: align, heightFactor: 1, child: child),
                ),
              ],
            ),
    );
    return error == null ? box : AntTooltip(message: error, child: box);
  }

  // A cell of a group's line, or of the line with the totals.
  Widget _summary(BuildContext context, RawDataGridSummary<R> summary) {
    final RawDataGridSummary(:column, :states, :label, :text) = summary;
    final words = RawWidgetsLocalizations.of(context),
        c = _look.part.colors,
        isFoot = summary.groupedBy == null;
    Widget line(String text, TextStyle style, {String? semanticsLabel}) => Text(
      text,
      style: style,
      semanticsLabel: semanticsLabel,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    final strong = _type(column).copyWith(fontWeight: FontWeight.w600);
    // A sum that is wider than its column is smaller, never cut.
    final total = text.isEmpty
        ? null
        : FittedBox(fit: BoxFit.scaleDown, child: line(text, strong));
    final start = _isLeft ? _sides.left : _sides.right,
        end = _isLeft ? _sides.right : _sides.left;
    final name = label == null
        ? null
        : Row(
            children: [
              if (isFoot)
                // In a line with the names, not with the boxes before them.
                SizedBox(width: start + (column.selectsRows ? _boxes : 0))
              else
                _plus(
                  depth: summary.depth,
                  isOpen: summary.isOpen,
                  onTap: summary.onToggle,
                ),
              Flexible(
                child: line(
                  label,
                  _look.words.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              if (!isFoot) ...[
                const SizedBox(width: 8),
                line(
                  words.formatDecimal(summary.rowCount),
                  _look.words.copyWith(color: c.textTertiary),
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
    final own = _look.part.look.backgroundColor ?? c.container;
    final cell = _ground(
      fill: isFoot || states.contains(WidgetState.selected)
          ? _fill({...states}..remove(WidgetState.hovered))
          : Color.alphaBlend(
              states.contains(WidgetState.hovered)
                  ? c.fillTertiary
                  : c.fillQuaternary,
              own,
            ),
      states: states,
      pinned: column.pinned,
      isHead: false,
      isFoot: isFoot,
      alignment: name != null
          ? null
          : column.numeric
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      padding: name == null ? _sides : EdgeInsetsDirectional.only(end: end),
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
    final part = _look.part;
    return _ground(
      fill: _fill(states),
      states: states,
      pinned: column.pinned,
      isHead: false,
      alignment: column.numeric
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      padding: _sides,
      child: !placeholder.isLate
          ? null
          : FractionallySizedBox(
              // As words are: not all as long.
              widthFactor: column.numeric
                  ? .4
                  : .4 + (index * 7 + column.label.hashCode) % 6 / 10,
              child: Container(
                height: MediaQuery.textScalerOf(context).scale(14),
                decoration: BoxDecoration(
                  color: part.colors.fillSecondary,
                  borderRadius: BorderRadius.circular(part.corners.sm),
                ),
              ),
            ),
    );
  }

  // In place of the first row that couldn't be loaded, and as high.
  Widget _failure(BuildContext context, Object _, VoidCallback retry) {
    final words = RawWidgetsLocalizations.of(context), c = _look.part.colors;
    return Container(
      constraints: BoxConstraints(minHeight: _row),
      decoration: BoxDecoration(
        color: _fill(const {}),
        border: Border(bottom: _look.line),
      ),
      padding: _sides + const EdgeInsets.symmetric(vertical: 4),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: Wrap(
          spacing: 12,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                AntIcon(
                  AntIcons.closeCircleFilled,
                  size: 14,
                  color: c.error.base,
                ),
                Flexible(
                  child: Text(words.searchFailedMessage, style: _look.words),
                ),
              ],
            ),
            AntButton(
              size: AntSize.small,
              onPressed: retry,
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
    final part = _look.part, c = part.colors, error = editor.errorText;
    final tone = error == null ? c.primary : c.error;
    return AntSurface(
      face: AntFace(
        fill: _fill(const {}),
        line: tone.base,
        radius: part.corners.sm,
        glow: part.isMobile ? null : tone.outline,
      ),
      child: Padding(
        padding: _sides,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              constraints: BoxConstraints(minHeight: _row),
              padding: const EdgeInsets.only(top: 4, bottom: 5),
              child: Align(
                heightFactor: 1,
                child: DefaultTextStyle.merge(
                  style: _type(editor.column),
                  child: editor.field,
                ),
              ),
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  error,
                  textAlign: editor.column.numeric ? TextAlign.end : null,
                  style: _look.words.copyWith(color: c.error.base),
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
    AntMessageType type, {
    String? action,
    VoidCallback? onAction,
  }) => RawToaster.maybeOf(context)?.show(
    RawToast(
      id: this,
      message: words,
      actionLabel: action,
      onAction: onAction,
      duration: type == AntMessageType.loading
          ? const Duration(seconds: 30)
          : Duration(seconds: action == null ? 3 : 10),
      data: type,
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
      AntMessageType.error,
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
            AntMessageType.loading,
          );
    final went = await fetch.result;
    if (!mounted) return;
    switch (went) {
      case RawDataGridFetchResult.done when fetch.copies:
        _message(words.copiedLabel, AntMessageType.success);
      case RawDataGridFetchResult.done || RawDataGridFetchResult.cancelled:
        _takeAway(busy);
      case RawDataGridFetchResult.late:
        // The press on the button is what the browser asks for.
        _message(
          rows ?? words.loadingLabel,
          AntMessageType.info,
          action: words.copyButtonLabel,
          onAction: fetch.again,
        );
      case RawDataGridFetchResult.failed:
        _message(
          words.searchFailedMessage,
          AntMessageType.error,
          action: words.retryButtonLabel,
          onAction: fetch.again,
        );
      case RawDataGridFetchResult.tooMany:
        _message(
          words.rowLimitLabel(RawDataGridFetch.rowLimit),
          AntMessageType.warning,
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
          AntDropdownItem(
            label: words.tableMenuHideLabel(nameOf(choice)),
            onPressed: choice.onPressed,
          ),
          const AntDropdownItem.divider(),
        ],
      for (final choice in choices)
        AntDropdownItem(
          label: nameOf(choice),
          checked: choice.shown,
          onPressed: choice.onPressed,
        ),
      const AntDropdownItem.divider(),
      AntDropdownItem(
        label: words.tableMenuShowAllLabel,
        onPressed: RawTableColumns.showAllOf(heading),
      ),
    ];
    if (_look.part.isMobile) {
      _columnSheet(words.tableMenuLabel, [
        for (final item in items)
          if (item.checked != null) item,
        items.last,
      ]);
      return;
    }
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

  // The columns on a phone, in a sheet from the bottom.
  void _columnSheet(String title, List<AntDropdownItem> items) =>
      showAntPopup<void>(
        context: context,
        semanticLabel: title,
        builder: (context) => SingleChildScrollView(
          child: AntList(
            // In line with the button that closes it.
            header: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(title),
            ),
            children: [
              for (final item in items)
                MergeSemantics(
                  child: Semantics(
                    checked: item.checked,
                    child: AntListItem(
                      title: Text(item.label),
                      leading: item.checked == null
                          ? null
                          : _check(context, item),
                      arrow: false,
                      enabled: item.enabled,
                      onPressed: () {
                        Navigator.of(context).pop();
                        item.onPressed?.call();
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
      );

  Widget _check(BuildContext context, RawMenuEntry column) => antCheckFace(
    AntPart(
      context,
      [AntTheme.of(context).checkboxStyle],
      {if (!column.enabled) WidgetState.disabled},
    ),
    value: column.checked,
  );

  // A column in the menu: with a checkbox, since usually most of them are shown.
  Widget _choice(
    BuildContext context,
    RawMenuEntry column,
    Set<WidgetState> states,
  ) => AntRow(
    label: Text(column.label),
    leading: _check(context, column),
    icons: true,
    states: states.difference(const {WidgetState.selected}),
  );

  List<AntDropdownItem> _cellItems(BuildContext context) {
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
        AntDropdownItem(
          label: words.cutButtonLabel,
          icon: const AntIcon(AntIcons.scissorOutlined),
          extra: keys(LogicalKeyboardKey.keyX),
          onPressed: () => unawaited(controller.cut()),
        ),
      AntDropdownItem(
        label: words.copyButtonLabel,
        icon: const AntIcon(AntIcons.copyOutlined),
        extra: keys(LogicalKeyboardKey.keyC),
        onPressed: () => unawaited(controller.copy()),
      ),
      if (_canChange) ...[
        AntDropdownItem(
          label: words.pasteButtonLabel,
          icon: const AntIcon(AntIcons.snippetsOutlined),
          extra: keys(LogicalKeyboardKey.keyV),
          onPressed: () => unawaited(controller.paste()),
        ),
        const AntDropdownItem.divider(),
        AntDropdownItem(
          label: words.clearButtonTooltip,
          icon: const AntIcon(AntIcons.clearOutlined),
          extra: keys(LogicalKeyboardKey.delete, alone: true),
          onPressed: controller.clear,
        ),
      ],
    ];
  }

  bool get _canChange =>
      widget.onRowsChanged != null || widget.controller.savesChanges;

  // The menu of the cells, and on a desktop also that of the columns.
  Widget _withMenu(BuildContext context, Widget child) {
    final items = _cellItems(context), label = widget.semanticLabel;
    if (_look.part.isMobile) {
      void show() => antShowActions(context, items, semanticLabel: label);
      return Semantics(
        container: true,
        label: label,
        onLongPress: show,
        child: GestureDetector(
          excludeFromSemantics: true,
          onLongPress: show,
          onSecondaryTap: show,
          child: child,
        ),
      );
    }
    final shown = _choices ?? items;
    final icons = shown.any((item) => item.leading != null);
    return Listener(
      onPointerDown: (event) {
        // From the menu of the columns right to that of a cell.
        if (_menu.isOpen && event.buttons == kSecondaryButton) {
          setState(() => _choices = null);
        }
      },
      child: RawContextMenu(
        controller: _menu,
        menuChildren: shown,
        semanticLabel: _choices == null
            ? label
            : RawWidgetsLocalizations.of(context).tableMenuLabel,
        regionLabel: label,
        motion: antPopoverMotion,
        onOpenChangeRequested: (request) {
          if (request.open) setState(() => _choices = null);
          return true;
        },
        itemBuilder: (context, entry, level, states) => entry.checked == null
            ? AntRow.item(entry, states: states, icons: icons)
            : _choice(context, entry, states),
        dividerBuilder: (context) => const AntMenuLine(),
        surfaceBuilder: (context, info, items) =>
            AntMenuPiece(info: info, style: null, rows: items),
        child: child,
      ),
    );
  }

  // The end of a heading, which people drag.
  Widget _edge(BuildContext context, Set<WidgetState> states) {
    final c = _look.part.colors;
    final isHeld = states.contains(WidgetState.dragged);
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: _finger
          ? Container(
              width: 2,
              height: 20,
              margin: const EdgeInsetsDirectional.only(end: 4),
              color: isHeld ? c.primary.base : c.border,
            )
          : isHeld
          ? Container(width: 2, color: c.primary.base)
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller,
        words = RawWidgetsLocalizations.of(context);
    final part = AntPart(context, [
      widget.style,
      AntTheme.of(context).tableStyle,
    ], const {});
    _look = AntTableLook(
      part,
      widget.size ?? (part.isMobile ? AntSize.middle : AntSize.small),
      bordered: widget.bordered,
    );
    final target = RawTapTargets.of(context).sizeOn().height;
    _finger = target >= 40;
    _inset = math.max(0, (target - (part.isMobile ? 22 : 16)) / 2);
    final TextStyle(:fontSize, height: lineHeight) = _look.words;
    final line =
        MediaQuery.textScalerOf(context).scale(fontSize!) * (lineHeight ?? 1);
    _row = math.max((line + _look.cell.vertical + 1).roundToDouble(), target);
    final c = part.colors;
    final grid = RawDataGrid<R>(
      key: _area,
      controller: controller,
      semanticLabel: widget.semanticLabel,
      rowExtent: _row,
      layout: widget.layout,
      onLayoutChanged: widget.onLayoutChanged,
      onChooseColumns: _chooseColumns,
      motion: const RawMotion.timed(duration: antMid, curve: antEaseInOut),
      edgeExtent: _finger ? 24 : 8,
      edgeBuilder: _edge,
      selectionExtent: _boxes,
      headingBuilder: _heading,
      cellBuilder: _cell,
      summaryBuilder: _summary,
      placeholderBuilder: _placeholder,
      failureBuilder: _failure,
      rangeBuilder: (context, states) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(part.corners.sm),
          border: Border.all(
            color: states.contains(WidgetState.focused)
                ? c.primary.base
                : c.border,
            width: 2,
          ),
        ),
      ),
      handleBuilder: (context) => Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: c.primary.base,
          border: Border.all(color: c.container, width: 2),
        ),
      ),
      onRowsChanged: widget.onRowsChanged,
      onLeftOut: (count) =>
          _message(words.valuesLeftOutLabel(count), AntMessageType.warning),
      onFetch: (fetch) => unawaited(_fetching(fetch)),
      onRefused: _refused,
      editorBuilder: _editor,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
    );
    return _look.frame(
      isDivided: true,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          _withMenu(context, grid),
          Positioned(
            top: _row,
            left: 0,
            right: 0,
            child: ListenableBuilder(
              listenable: controller,
              builder: (context, _) => controller.rowCount > 0
                  ? const SizedBox.shrink()
                  : Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        border: Border(bottom: _look.line),
                      ),
                      child: AntEmpty(
                        image: AntEmptyImage.simple,
                        description: Text(
                          controller.rows.isEmpty
                              ? words.noDataLabel
                              : words.noResultsLabel,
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

// The shadow beside a pinned column, over those that scroll away under it: dark at
// its edge, and gone after 12 pixels.
class _Beside extends CustomPainter {
  const _Beside(this.color, {required this.toRight});

  final Color color;
  final bool toRight;

  static const double _wide = 12;

  // How much is left of a blur of 8 whose edge is 2 away.
  static const _left = [.69, .5, .31, .16, .07, .02, 0.0];

  @override
  void paint(Canvas canvas, Size size) {
    final box = Rect.fromLTWH(
      toRight ? size.width : -_wide,
      0,
      _wide,
      size.height,
    );
    canvas.drawRect(
      box,
      Paint()
        ..shader = LinearGradient(
          begin: toRight ? Alignment.centerLeft : Alignment.centerRight,
          end: toRight ? Alignment.centerRight : Alignment.centerLeft,
          colors: [
            for (final share in _left) color.withValues(alpha: color.a * share),
          ],
        ).createShader(box),
    );
  }

  @override
  bool shouldRepaint(_Beside old) =>
      color != old.color || toRight != old.toRight;
}
