/// A table of thousands of rows that people arrange, copy from and type in.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'choices.dart';
import 'collections.dart';
import 'feedback.dart' show CarbonTone;
import 'icons.dart';
import 'layer.dart';
import 'overlays.dart' show CarbonToastLook;
import 'parts/menu.dart';
import 'parts/styled.dart';
import 'popovers.dart';
import 'theme.dart';

/// A table of thousands of rows that scrolls down under its headings and
/// sideways. For some dozens of rows use a [CarbonDataTable].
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
/// CarbonDataGrid<({String task, double hours})>(
///   controller: entries,
///   semanticLabel: 'Time entries',
/// )
/// ```
///
/// {@category Lists and data}
class CarbonDataGrid<R extends Object> extends StatefulWidget {
  /// A grid of the rows in [controller].
  const CarbonDataGrid({
    super.key,
    required this.controller,
    this.semanticLabel,
    this.layout = const RawTableLayout(),
    this.onLayoutChanged,
    this.onRowsChanged,
    this.cellBuilder,
    this.size,
    this.zebra = false,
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

  /// Builds a cell in place of its text, such as a [CarbonTag]; return null for a
  /// cell with its text. A yes or no shows a check mark without it, or a
  /// checkbox where people can change it.
  final Widget? Function(BuildContext context, RawDataGridCell<R> cell)?
  cellBuilder;

  /// The height of a row. When null, it is [CarbonTableSize.md], or
  /// [CarbonTableSize.lg] for a finger. In [CarbonTableSize.xl] the texts stand at
  /// the top.
  final CarbonTableSize? size;

  /// Whether every second row is darker, in place of a line between all of them:
  /// Carbon's zebra stripes.
  final bool zebra;

  /// The focus of the grid; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it comes, if nothing else has it.
  final bool autofocus;

  /// Its style, over [CarbonThemeData.tableStyle]. `backgroundColor` is that of the
  /// rows, `side` and `sideColor` are the lines between them, and `padding` is that
  /// of a cell.
  ///
  /// Doesn't use `iconColor`, `shape`, `borderRadius`, `corners`, `iconSize`,
  /// `shadows` and `overlayColor`.
  final CarbonStyle? style;

  @override
  State<CarbonDataGrid<R>> createState() => _CarbonDataGridState<R>();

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
      ..add(EnumProperty<CarbonTableSize>('size', size, defaultValue: null))
      ..add(FlagProperty('zebra', value: zebra, ifTrue: 'zebra'))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<CarbonStyle>('style', style, defaultValue: null),
      );
  }
}

class _CarbonDataGridState<R extends Object> extends State<CarbonDataGrid<R>> {
  // One menu for the cells, and for the columns while [_choices] has some.
  final _menu = MenuController();
  final _area = GlobalKey();
  List<RawMenuEntry>? _choices;

  late CarbonThemeData _theme;
  late RawStyleOf _style;
  // The layer that the rows are.
  late int _level;
  late TextStyle _words;
  late EdgeInsets _sides;
  late Color _line;
  late bool _isLeft;
  late double _row;
  // Whether a finger needs more room, and to see what it drags.
  late bool _finger;
  // Whether the texts stand at the top of a row, and not in its middle.
  late bool _isTall;

  static const double _boxes = 48;

  CarbonColors get _colors => _theme.colors;

  TextStyle get _strong =>
      _theme.textTheme.headingCompact01.copyWith(color: _colors.textPrimary);

  // A cell's background with its lines. With a [frame] it has that in place of them.
  Widget _ground({
    required Color fill,
    required Set<WidgetState> states,
    RawDataGridPin? pinned,
    Color? line,
    Color? frame,
    BorderSide end = BorderSide.none,
    bool isFoot = false,
    AlignmentGeometry alignment = Alignment.center,
    EdgeInsetsGeometry? padding,
    Widget? child,
  }) {
    final c = _colors;
    final isMoved = states.contains(WidgetState.dragged);
    final moved = BorderSide(color: c.borderStrongAt(_level));
    final under = states.contains(WidgetState.scrolledUnder) && !isMoved
        ? BorderSide(color: c.borderSubtleAt(_level))
        : BorderSide.none;
    var content = child;
    if (padding != null) content = Padding(padding: padding, child: content);
    content = Align(alignment: alignment, child: content);
    if (_isTall) {
      content = Align(
        alignment: Alignment.topCenter,
        child: SizedBox(height: _tallLine, child: content),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        // Above the totals, over the line of the last row.
        boxShadow: isFoot
            ? [BoxShadow(color: _line, offset: const Offset(0, -1))]
            : null,
        border: frame != null
            ? Border.all(color: frame, width: 2)
            : BorderDirectional(
                bottom: line == null
                    ? BorderSide.none
                    : BorderSide(color: line),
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

  // The first line of a tall row, with the space above it and as much below.
  double get _tallLine =>
      2 * CarbonSpacing.spacing05 +
      MediaQuery.textScalerOf(context).scale(_words.fontSize!) *
          (_words.height ?? 1);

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
    final arrow = switch (sort) {
      _ when !column.sortable || sort == null && !over => null,
      RawSortDirection.ascending => CarbonIcons.arrowUp,
      RawSortDirection.descending => CarbonIcons.arrowDown,
      null => CarbonIcons.arrowsVertical,
    };
    return _ground(
      fill: sort != null || over && column.sortable
          ? c.layerSelectedHoverAt(_level)
          : c.layerAccentAt(_level),
      states: states,
      pinned: column.pinned,
      frame: states.contains(WidgetState.focused) ? c.focus : null,
      // Where people can drag it.
      end: over && canSize && !_finger
          ? BorderSide(color: c.borderStrongAt(_level), width: 2)
          : BorderSide.none,
      child: column.selectsRows
          ? _selectAll(heading)
          : DefaultTextStyle(
              style: _strong,
              child: CustomMultiChildLayout(
                delegate: _HeadingLayout(
                  sides: _sides,
                  isLeft: _isLeft != column.numeric,
                  isBeside: column.numeric,
                ),
                children: [
                  LayoutId(
                    id: _HeadingPart.label,
                    child:
                        column.labelWidget ??
                        Text(
                          column.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                  ),
                  if (arrow != null)
                    LayoutId(
                      id: _HeadingPart.arrow,
                      child: CarbonIcon(arrow, size: 16, color: c.iconPrimary),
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

  // A checkbox that takes no keyboard, with room round it to press. One that
  // selects rows is in the middle of its column, or 3 further in, as Carbon's; any
  // other is under its heading.
  Widget _box({
    required bool? value,
    required ValueChanged<bool?>? onChanged,
    String? semanticLabel,
    bool selects = true,
  }) {
    final room = _finger ? _boxes : 24.0;
    final shift = selects ? 3.0 : (_theme.metrics.checkSide - room) / 2;
    return Transform.translate(
      offset: Offset(_isLeft ? shift : -shift, 0),
      child: RawTapTargetScope(
        targets: RawTapTargets(
          touch: Size.square(room),
          pointer: Size.square(room),
        ),
        child: ExcludeFocus(
          child: CarbonCheckbox(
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

  // The background of a row at [index], or of one that isn't striped.
  Color _fill(
    Set<WidgetState> states, {
    int index = 0,
    bool isRowSelected = false,
  }) {
    final c = _colors;
    final over = states.contains(WidgetState.hovered);
    final own = isRowSelected
        ? (over ? c.layerSelectedHoverAt(_level) : c.layerSelectedAt(_level))
        : over
        ? c.layerHoverAt(_level)
        : widget.zebra && index.isOdd
        ? c.layerAccentAt(_level)
        : _style.backgroundColor ?? c.layerAt(_level);
    final isChosen =
        states.contains(WidgetState.selected) &&
        !isRowSelected &&
        !states.contains(WidgetState.focused);
    return isChosen
        ? Color.alphaBlend(c.backgroundBrand.withValues(alpha: .2), own)
        : own;
  }

  // The line under a row. One under the mouse, and a striped one, has none.
  Color? _under(Set<WidgetState> states, {bool isRowSelected = false}) =>
      widget.zebra || states.contains(WidgetState.hovered)
      ? null
      : isRowSelected
      ? _colors.layerActiveAt(_level)
      : _line;

  // The arrow that opens a group or a row of a tree, with the space before it. A
  // row that holds nothing keeps the space, so that all names stand in a line.
  // In a line that starts in the column of the checkboxes ([underBoxes]), the first
  // arrow is under those and the names are under the texts.
  Widget _arrow({
    required int depth,
    required bool isOpen,
    required VoidCallback? onTap,
    bool underBoxes = false,
  }) {
    final start = _isLeft ? _sides.left : _sides.right,
        step = _finger ? CarbonSpacing.spacing05 : CarbonSpacing.spacing07;
    final (before, after) = switch (depth) {
      _ when !underBoxes => (start + step * depth, CarbonSpacing.spacing05),
      0 => (_boxes / 2 - 5, _boxes / 2 - 11 + start),
      _ => (_boxes + start + step * (depth - 1), CarbonSpacing.spacing05),
    };
    if (onTap == null) {
      return SizedBox(width: before + 16 + after);
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsetsDirectional.only(start: before, end: after),
        child: Center(
          widthFactor: 1,
          child: AnimatedRotation(
            turns: isOpen ? 0 : (_isLeft ? -.25 : .25),
            duration: rawReduceMotionOf(context)
                ? Duration.zero
                : CarbonMotion.fast01,
            curve: CarbonMotion.standardCurve,
            child: CarbonIcon(
              CarbonIcons.chevronDown,
              size: 16,
              color: _colors.iconPrimary,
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
    final align = _sideOf(column);
    final isStrong =
        isRowSelected ||
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.focused);
    final style = _type(
      column,
      isStrong && _style.foregroundColor == null
          ? _words.copyWith(color: c.textPrimary)
          : _words,
    );
    var child =
        widget.cellBuilder?.call(context, cell) ??
        switch (cell.value) {
          final bool yes when cell.onChanged != null => _box(
            value: yes,
            semanticLabel: column.label,
            onChanged: cell.onChanged,
            selects: column.selectsRows,
          ),
          true => CarbonIcon(
            CarbonIcons.checkmark,
            size: 16,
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
      final sign = CarbonIcon(
        CarbonIcons.warningFilled,
        size: 16,
        color: c.supportError,
      );
      child = Row(
        spacing: CarbonSpacing.spacing03,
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
      fill: _fill(states, index: cell.index, isRowSelected: isRowSelected),
      states: states,
      pinned: column.pinned,
      line: _under(states, isRowSelected: isRowSelected),
      frame: error != null
          ? c.supportError
          : states.contains(WidgetState.focused)
          ? c.focus
          : null,
      alignment: column.selectsRows ? Alignment.center : align,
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
                _arrow(depth: depth, isOpen: cell.isOpen, onTap: cell.onToggle),
                Expanded(
                  child: Align(alignment: align, heightFactor: 1, child: child),
                ),
              ],
            ),
    );
    return error == null ? box : CarbonTooltip(message: error, child: box);
  }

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
                _arrow(
                  depth: summary.depth,
                  isOpen: summary.isOpen,
                  onTap: summary.onToggle,
                  underBoxes: column.selectsRows,
                ),
              Flexible(child: line(label, _strong)),
              if (!isFoot) ...[
                const SizedBox(width: CarbonSpacing.spacing03),
                line(
                  words.formatDecimal(summary.rowCount),
                  _words,
                  semanticsLabel: words.rowCountLabel(summary.rowCount),
                ),
              ],
              if (total != null) ...[
                const SizedBox(width: CarbonSpacing.spacing03),
                const Spacer(),
                total,
              ],
            ],
          );
    final over = {...states}..remove(WidgetState.hovered);
    final cell = _ground(
      fill: !isFoot
          ? _fill(states)
          : over.contains(WidgetState.selected)
          ? _fill(over)
          : c.layerAccentAt(_level),
      states: states,
      pinned: column.pinned,
      line: isFoot ? null : _under(states),
      frame: states.contains(WidgetState.focused) ? c.focus : null,
      isFoot: isFoot,
      alignment: name != null ? Alignment.center : _sideOf(column),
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
    return _ground(
      fill: _fill(states, index: index),
      states: states,
      pinned: column.pinned,
      line: _under(states),
      alignment: _sideOf(column),
      padding: _sides,
      child: !placeholder.isLate || column.selectsRows
          ? null
          : Container(
              // Carbon's are all as long.
              width: 64,
              height: MediaQuery.textScalerOf(context).scale(16),
              color: _colors.skeletonElement,
            ),
    );
  }

  // In place of the first row that couldn't be loaded, and as high.
  Widget _failure(BuildContext context, Object _, VoidCallback retry) {
    final words = RawWidgetsLocalizations.of(context), c = _colors;
    return Container(
      constraints: BoxConstraints(minHeight: _row),
      decoration: BoxDecoration(
        color: _fill(const {}),
        border: Border(bottom: BorderSide(color: _line)),
      ),
      // With the line it is 8 more than the button.
      padding: _sides + const EdgeInsets.only(top: 4, bottom: 3),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: Wrap(
          spacing: CarbonSpacing.spacing05,
          runSpacing: CarbonSpacing.spacing02,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: CarbonSpacing.spacing03,
              children: [
                CarbonIcon(
                  CarbonIcons.errorFilled,
                  size: 16,
                  color: c.supportError,
                ),
                Flexible(
                  child: Text(
                    words.searchFailedMessage,
                    style: _words.copyWith(color: c.textPrimary),
                  ),
                ),
              ],
            ),
            CarbonButton.text(
              small: true,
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
    final c = _colors, error = editor.errorText, column = editor.column;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _fill(const {}),
        border: Border.all(
          color: error == null ? c.focus : c.supportError,
          width: 2,
        ),
        boxShadow: error == null ? null : c.dropShadow,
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
                alignment: _isTall ? Alignment.topCenter : Alignment.center,
                heightFactor: 1,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: _isTall ? CarbonSpacing.spacing05 : 3,
                  ),
                  child: DefaultTextStyle.merge(
                    style: _type(column, _words.copyWith(color: c.textPrimary)),
                    child: editor.field,
                  ),
                ),
              ),
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: CarbonSpacing.spacing03),
                child: Row(
                  mainAxisAlignment: column.numeric
                      ? MainAxisAlignment.end
                      : MainAxisAlignment.start,
                  spacing: CarbonSpacing.spacing03,
                  children: [
                    CarbonIcon(
                      CarbonIcons.warningFilled,
                      size: 16,
                      color: c.supportError,
                    ),
                    Flexible(
                      child: Text(
                        error,
                        style: _theme.textTheme.helperText01.copyWith(
                          color: c.textError,
                        ),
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
    CarbonTone tone, {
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
      data: CarbonToastLook(tone, null, false),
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
      CarbonTone.danger,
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
            CarbonTone.info,
            duration: const Duration(seconds: 30),
          );
    final went = await fetch.result;
    if (!mounted) return;
    switch (went) {
      case RawDataGridFetchResult.done when fetch.copies:
        _message(words.copiedLabel, CarbonTone.success);
      case RawDataGridFetchResult.done || RawDataGridFetchResult.cancelled:
        _takeAway(busy);
      case RawDataGridFetchResult.late:
        // The press on the button is what the browser asks for.
        _message(
          rows ?? words.loadingLabel,
          CarbonTone.info,
          action: words.copyButtonLabel,
          onAction: fetch.again,
        );
      case RawDataGridFetchResult.failed:
        _message(
          words.searchFailedMessage,
          CarbonTone.danger,
          action: words.retryButtonLabel,
          onAction: fetch.again,
        );
      case RawDataGridFetchResult.tooMany:
        _message(
          words.rowLimitLabel(RawDataGridFetch.rowLimit),
          CarbonTone.warning,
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
        menu = [_theme.menuStyle],
        panel = RawStyleOf(menu, const {});
    final spring = carbonSpring(panel) ?? CarbonMotion.of(context).panelSpring;
    final hasMarks = items.any((item) => item.checked != null);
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
        motion: RawMotion.spring(
          dampingRatio: spring.dampingRatio,
          stiffness: spring.stiffness,
        ),
        onOpenChangeRequested: (request) {
          if (request.open) setState(() => _choices = null);
          return true;
        },
        itemBuilder: (context, entry, level, states) => CarbonMenuRow(
          label: entry.label,
          enabled: entry.enabled,
          checked: hasMarks ? entry.checked ?? false : null,
          trailing: entry.shortcut == null ? null : Text(entry.shortcut!),
          styles: menu,
          focused: states.contains(WidgetState.focused),
          highlighted:
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed),
        ),
        dividerBuilder: (context) => Container(
          height: 1,
          margin: const EdgeInsets.symmetric(vertical: CarbonSpacing.spacing02),
          color: _colors.borderSubtle01,
        ),
        surfaceBuilder: (context, info, rows) => CarbonPanelReveal(
          animation: info.animation,
          below: info.side != RawPopoverSide.above,
          child: ConstrainedBox(
            constraints: carbonConstraints(
              panel,
              minWidth: carbonMenuMinWidth,
              maxWidth: carbonRem(context, carbonMenuMaxWidth),
            ),
            child: IntrinsicWidth(
              child: CarbonPanel(
                style: panel,
                maxHeight: carbonMenuHeight(panel, info.maxSize.height, 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: rows,
                ),
              ),
            ),
          ),
        ),
        child: child,
      ),
    );
  }

  // The end of a heading, which people drag.
  Widget _edge(BuildContext context, Set<WidgetState> states) {
    final c = _colors;
    final isHeld = states.contains(WidgetState.dragged);
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: isHeld
          ? Container(width: 2, color: c.buttonSecondaryHover)
          : _finger
          ? Container(
              width: 2,
              height: 20,
              margin: const EdgeInsetsDirectional.only(end: 4),
              color: c.borderStrongAt(_level),
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller,
        words = RawWidgetsLocalizations.of(context);
    _theme = CarbonTheme.of(context);
    _style = RawStyleOf([widget.style, _theme.tableStyle], const {});
    _level = CarbonLayer.levelOf(context) + 1;
    _isLeft = Directionality.of(context) == TextDirection.ltr;
    final c = _colors, side = _style.side;
    _line = side?.style == BorderStyle.none
        ? const Color(0x00000000)
        : side?.color ?? _style.sideColor ?? c.borderSubtleAt(_level);
    _words = _theme.textTheme.bodyCompact01
        .merge(_style.textStyle)
        .copyWith(color: _style.foregroundColor ?? c.textSecondary);
    final room = _style.padding(Directionality.of(context));
    _sides = EdgeInsets.only(
      left: room?.left ?? CarbonSpacing.spacing05,
      right: room?.right ?? CarbonSpacing.spacing05,
    );
    final targets = RawTapTargets.of(context);
    _finger = targets.inputOn() == RawInput.touch;
    final size =
        widget.size ?? (_finger ? CarbonTableSize.lg : CarbonTableSize.md);
    _isTall = size == CarbonTableSize.xl;
    _row = math.max(
      carbonGrownHeight(context, switch (size) {
        CarbonTableSize.xs => 24,
        CarbonTableSize.sm => 32,
        CarbonTableSize.md => 40,
        CarbonTableSize.lg => 48,
        CarbonTableSize.xl => 64,
      }).roundToDouble(),
      targets.sizeOn().height,
    );
    final grid = RawDataGrid<R>(
      key: _area,
      controller: controller,
      semanticLabel: widget.semanticLabel,
      rowExtent: _row,
      layout: widget.layout,
      onLayoutChanged: widget.onLayoutChanged,
      onChooseColumns: _chooseColumns,
      motion: const RawMotion.timed(
        duration: CarbonMotion.moderate01,
        curve: CarbonMotion.standardCurve,
      ),
      edgeExtent: _finger ? 24 : 8,
      edgeBuilder: _edge,
      headingBuilder: _heading,
      cellBuilder: _cell,
      summaryBuilder: _summary,
      placeholderBuilder: _placeholder,
      failureBuilder: _failure,
      rangeBuilder: (context, states) => DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(
            color: states.contains(WidgetState.focused)
                ? c.focus
                : c.borderStrongAt(_level),
          ),
        ),
      ),
      handleBuilder: (context) => Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: c.focus,
          border: Border.all(color: c.layerAt(_level), width: 2),
        ),
      ),
      onRowsChanged: widget.onRowsChanged,
      onLeftOut: (count) =>
          _message(words.valuesLeftOutLabel(count), CarbonTone.warning),
      onFetch: (fetch) => unawaited(_fetching(fetch)),
      onRefused: _refused,
      editorBuilder: _editor,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
    );
    return carbonSized(
      _style,
      CarbonLayer.above(
        context,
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: CarbonSpacing.spacing05,
                          vertical: CarbonSpacing.spacing09,
                        ),
                        decoration: BoxDecoration(
                          color: _fill(const {}),
                          border: Border(bottom: BorderSide(color: _line)),
                        ),
                        child: Text(
                          controller.rows.isEmpty
                              ? words.noDataLabel
                              : words.noResultsLabel,
                          textAlign: TextAlign.center,
                          style: _words,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _HeadingPart { label, arrow }

// The words of a heading and its arrow. The words stand where they do in the
// cells, and keep the whole width while there is no arrow. In a narrow column the
// arrow goes into the space beside them, so that they stay whole for longer.
class _HeadingLayout extends MultiChildLayoutDelegate {
  _HeadingLayout({
    required this.sides,
    required this.isLeft,
    required this.isBeside,
  });

  final EdgeInsets sides;

  // Whether the words are at the left, and the arrow right of them.
  final bool isLeft;

  // Whether the arrow is beside the words, and not at the other side.
  final bool isBeside;

  static const double _gap = CarbonSpacing.spacing03;
  static const double _least = CarbonSpacing.spacing02;

  @override
  void performLayout(Size size) {
    final (near, far) = isLeft
        ? (sides.left, sides.right)
        : (sides.right, sides.left);
    final arrow = hasChild(_HeadingPart.arrow)
        ? layoutChild(_HeadingPart.arrow, BoxConstraints.loose(size))
        : null;
    final room = arrow == null
        ? far
        : arrow.width + _gap + math.min(far, _least);
    final label = layoutChild(
      _HeadingPart.label,
      BoxConstraints(
        maxWidth: math.max(0, size.width - near - room),
        maxHeight: size.height,
      ),
    );
    void place(_HeadingPart part, Size child, double at) => positionChild(
      part,
      Offset(
        isLeft ? at : size.width - at - child.width,
        (size.height - child.height) / 2,
      ),
    );
    place(_HeadingPart.label, label, near);
    if (arrow == null) return;
    final beside = near + label.width + _gap;
    place(
      _HeadingPart.arrow,
      arrow,
      isBeside ? beside : math.max(beside, size.width - far - arrow.width),
    );
  }

  @override
  bool shouldRelayout(_HeadingLayout old) =>
      sides != old.sides || isLeft != old.isLeft || isBeside != old.isBeside;
}
