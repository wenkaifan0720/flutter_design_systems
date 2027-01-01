/// A table of thousands of rows whose cells can be selected, copied and changed.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../glyphs.dart';
import '../helpers/cap_label.dart';
import '../helpers/controls.dart';
import '../helpers/kit_paint.dart';
import '../helpers/pointer_tint.dart';
import '../helpers/styled.dart';
import '../helpers/field.dart';
import '../localizations.dart';
import '../theme.dart';
import 'check.dart';
import 'button.dart';
import 'menu.dart';
import 'toast.dart';
import 'tooltip.dart';

const double _header = 30;
const double _row = 32;

/// A table of thousands of rows that scrolls down under its headings and
/// sideways. For some dozens of rows use a [MinimalDataTable].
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
/// MinimalDataGrid<({String task, double hours})>(controller: entries, semanticLabel: 'Time entries')
/// ```
class MinimalDataGrid<R extends Object> extends StatelessWidget {
  /// A grid of the rows in [controller].
  const MinimalDataGrid({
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

  /// Builds a cell in place of its text, such as a status badge; return null for
  /// a cell with its text. A yes or no shows a check mark without it, or a
  /// checkbox where people can change it.
  final Widget? Function(BuildContext context, RawDataGridCell<R> cell)?
  cellBuilder;

  /// The focus of the grid; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it comes, if nothing else has it.
  final bool autofocus;

  /// Its style, over [MinimalComponentThemes.table], as [MinimalTable.style].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `padding` (its sides),
  /// `textStyle`, `iconSize`, `side` and `sideColor`.
  final MinimalStyle? style;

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
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }

  RawStyleOf _styleAt(MinimalThemeData t, Set<WidgetState> states) =>
      RawStyleOf([style, t.components.table], states);

  // The space at both sides of a cell.
  EdgeInsets _room(BuildContext context, RawStyleOf so) =>
      switch (so.paddingIn(context)) {
        null => const EdgeInsets.symmetric(horizontal: MinimalSpacing.s12),
        final EdgeInsets room => EdgeInsets.only(
          left: room.left,
          right: room.right,
        ),
      };

  // A cell's ground and its lines. Under a pinned column others scroll away: the
  // line between them is stronger.
  Decoration _ground(
    MinimalThemeData t,
    RawDataGridPin? pinned,
    Set<WidgetState> states, {
    required Color fill,
    required BorderSide rule,
    bool isFoot = false,
  }) {
    final over = states.contains(WidgetState.scrolledUnder),
        moved = states.contains(WidgetState.dragged);
    final strong = rule.copyWith(color: t.borderStrong);
    return BoxDecoration(
      color: fill,
      // Above the totals, over the line of the last row.
      boxShadow: isFoot
          ? [BoxShadow(color: strong.color, offset: Offset(0, -strong.width))]
          : null,
      border: BorderDirectional(
        bottom: rule,
        start: moved || over && pinned == RawDataGridPin.end
            ? strong
            : BorderSide.none,
        end: moved || over && pinned == RawDataGridPin.start ? strong : rule,
      ),
    );
  }

  Widget _heading(BuildContext context, RawDataGridHeading<R> heading) {
    final t = context.minimalTheme;
    final RawDataGridHeading(:column, :sort, :states) = heading;
    final so = _styleAt(t, states);
    final sorted = sort != null, selects = column.selectsRows;
    return Container(
      decoration: _ground(
        t,
        column.pinned,
        states,
        fill: t.muted,
        rule: so.rule(t.rule),
      ),
      foregroundDecoration: minimalStateLayer(
        t,
        const RoundedRectangleBorder(),
        // While it is moved it is no longer pressed.
        states.contains(WidgetState.dragged) ? const {} : states,
        inside: true,
      ),
      padding: selects ? null : _room(context, so),
      alignment: selects
          ? Alignment.center
          : column.numeric
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: selects
          ? _selectAll(context, heading)
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: switch (column.labelWidget) {
                    final label? => label,
                    null => Text(
                      upperCaseFor(
                        column.label,
                        Localizations.maybeLocaleOf(context),
                      ),
                      semanticsLabel: column.label,
                      // The heading's type of a [MinimalTable].
                      style: t.label
                          .copyWith(fontSize: 11)
                          .c(sorted ? t.foreground : t.mutedForeground),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  },
                ),
                if (sorted) ...[
                  const SizedBox.square(dimension: 2),
                  MinimalGlyph(
                    sort == RawSortDirection.ascending
                        ? RawGlyph.sortAscending
                        : RawGlyph.sortDescending,
                    size: so.iconSize ?? 12,
                    color: t.foreground,
                  ),
                ],
              ],
            ),
    );
  }

  Widget? _selectAll(BuildContext context, RawDataGridHeading<R> heading) =>
      switch (heading.selection) {
        null => null,
        final selection => ExcludeFocus(
          child: MinimalCheckbox(
            value: selection == RawDataTableSelection.all,
            mixed: selection == RawDataTableSelection.some,
            onChanged: switch (heading.onSelectAll) {
              null => null,
              final select => (_) => select(),
            },
          ),
        ),
      };

  TextStyle _type(
    MinimalThemeData t,
    RawStyleOf so,
    RawDataGridColumn<R> column,
  ) => so.text(
    column.numeric ? t.monoValue : t.bodySmall,
    so.foregroundColor ?? t.foreground,
  );

  // The words stand where they do in the cell, which is [row] high. Several lines
  // and what is wrong go over the rows below.
  Widget _editor(
    BuildContext context,
    RawDataGridEditor<R> editor,
    double row,
  ) {
    final t = context.minimalTheme;
    final so = _styleAt(t, const {WidgetState.focused});
    final error = editor.errorText, rule = so.rule(t.rule);
    return Container(
      padding: _room(context, so),
      // The lines of the cell, so that its words stay where they are.
      decoration: _ground(
        t,
        editor.column.pinned,
        const {},
        fill: so.backgroundColor ?? minimalBackgroundColor(context),
        rule: rule,
      ),
      foregroundDecoration: BoxDecoration(
        border: Border.all(
          color: error == null ? t.ring : t.destructive,
          width: t.focusWidth,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            constraints: BoxConstraints(minHeight: row - rule.width),
            padding: const EdgeInsets.symmetric(vertical: MinimalSpacing.s4),
            child: Align(
              heightFactor: 1,
              child: minimalCapLabel(
                DefaultTextStyle.merge(
                  style: _type(t, so, editor.column),
                  child: editor.field,
                ),
              ),
            ),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: MinimalSpacing.s8),
              child: Text(error, style: t.caption.c(t.destructiveText)),
            ),
        ],
      ),
    );
  }

  // A cell's ground with what a mouse and the selection add to it.
  Color _fill(MinimalThemeData t, Color ground, Set<WidgetState> states) {
    var fill = states.contains(WidgetState.selected)
        ? Color.alphaBlend(t.selection, ground)
        : ground;
    if (states.contains(WidgetState.hovered)) {
      fill = Color.alphaBlend(
        minimalPressColor(
          t,
          backgroundColor: fill,
        ).withValues(alpha: minimalHoverShare(t, ground)),
        fill,
      );
    }
    return fill;
  }

  // The arrow that opens a group or a row of a tree, with the space before it. A
  // row that holds nothing keeps the space, so that all names stand in a line.
  Widget _arrow(
    BuildContext context, {
    required double before,
    required bool isOpen,
    required VoidCallback? onTap,
  }) {
    final t = context.minimalTheme;
    final finger = minimalTapTargetHeight(context) >= 40;
    final turn = Directionality.of(context) == TextDirection.rtl ? -.25 : .25;
    final arrow = Padding(
      padding: EdgeInsetsDirectional.only(
        start: before,
        end: finger ? MinimalSpacing.s16 : MinimalSpacing.s8,
      ),
      child: SizedBox(
        width: MinimalIconSize.i14,
        height: double.infinity,
        child: onTap == null
            ? null
            : AnimatedRotation(
                turns: isOpen ? turn : 0,
                duration: context.minimalStill
                    ? Duration.zero
                    : MinimalMotion.of(context).base,
                child: MinimalGlyph(
                  RawGlyph.chevronEnd,
                  size: MinimalIconSize.i14,
                  color: t.mutedForeground,
                ),
              ),
      ),
    );
    return onTap == null
        ? arrow
        : GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: onTap,
            child: arrow,
          );
  }

  // How much further in each level of a tree and of groups is.
  static const double _indent = 16;

  // How wide the column of check boxes is.
  static double _boxes(BuildContext context) =>
      RawTapTargets.of(context).sizeOn().height >= 40 ? 48 : 40;

  // A cell of a group's line, or of the line with the totals.
  Widget _summary(BuildContext context, RawDataGridSummary<R> summary) {
    final t = context.minimalTheme;
    final RawDataGridSummary(:column, :states, :label, :text) = summary;
    final so = _styleAt(t, states), room = _room(context, so);
    final isFoot = summary.groupedBy == null;
    final words = RawWidgetsLocalizations.of(context);
    Widget line(String text, TextStyle style, {String? semanticsLabel}) =>
        minimalCapLabel(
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
            child: line(text, _type(t, so, column).medium),
          );
    final before = Directionality.of(context) == TextDirection.ltr
        ? room.left
        : room.right;
    final name = label == null
        ? null
        : Row(
            children: [
              if (!isFoot)
                _arrow(
                  context,
                  before: before + _indent * summary.depth,
                  isOpen: summary.isOpen,
                  onTap: summary.onToggle,
                )
              else
                // In a line with the names, not with the boxes before them.
                SizedBox(
                  width: before + (column.selectsRows ? _boxes(context) : 0),
                ),
              Flexible(
                child: line(
                  label,
                  so.text(
                    t.bodySmall.medium,
                    so.foregroundColor ?? t.foreground,
                  ),
                ),
              ),
              if (!isFoot) ...[
                const SizedBox.square(dimension: MinimalSpacing.s8),
                line(
                  words.formatDecimal(summary.rowCount),
                  t.monoValue.c(t.mutedForeground),
                  semanticsLabel: words.rowCountLabel(summary.rowCount),
                ),
              ],
              if (total != null) ...[
                const SizedBox.square(dimension: MinimalSpacing.s8),
                const Spacer(),
                total,
              ],
            ],
          );
    final cell = Container(
      decoration: _ground(
        t,
        column.pinned,
        states,
        fill: _fill(t, t.muted, states),
        rule: so.rule(t.rule),
        isFoot: isFoot,
      ),
      padding: name == null
          ? room
          : EdgeInsetsDirectional.only(
              end: Directionality.of(context) == TextDirection.ltr
                  ? room.right
                  : room.left,
            ),
      alignment: name != null
          ? null
          : column.numeric
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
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
    final t = context.minimalTheme;
    final RawDataGridPlaceholder(:column, :states, :index) = placeholder;
    final so = _styleAt(t, states);
    return Container(
      decoration: _ground(
        t,
        column.pinned,
        states,
        fill: _fill(
          t,
          so.backgroundColor ?? minimalBackgroundColor(context),
          states,
        ),
        rule: so.rule(t.rule),
      ),
      padding: _room(context, so),
      alignment: column.numeric
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: !placeholder.isLate
          ? null
          : FractionallySizedBox(
              // As words are: not all as long.
              widthFactor: column.numeric
                  ? .4
                  : .4 + (index * 7 + column.label.hashCode) % 6 / 10,
              child: Container(
                height: MediaQuery.textScalerOf(context).scale(8),
                decoration: ShapeDecoration(
                  shape: t.shapes.mark,
                  color: t.isLightAppearance ? t.border : t.borderStrong,
                ),
              ),
            ),
    );
  }

  // In place of the first row that couldn't be loaded, and as high.
  Widget _failure(
    BuildContext context,
    VoidCallback retry, {
    required double row,
  }) {
    final t = context.minimalTheme;
    final so = _styleAt(t, const {}), room = _room(context, so);
    return Container(
      constraints: BoxConstraints(minHeight: row),
      decoration: BoxDecoration(
        color: so.backgroundColor ?? minimalBackgroundColor(context),
        border: Border(bottom: so.rule(t.rule)),
      ),
      padding: EdgeInsets.fromLTRB(room.left, 3, room.right, 3),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: Wrap(
          spacing: MinimalSpacing.s12,
          runSpacing: MinimalSpacing.s4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                MinimalGlyph(
                  RawGlyph.error,
                  size: MinimalIconSize.i14,
                  color: t.mutedForeground,
                ),
                const SizedBox.square(dimension: MinimalSpacing.s8),
                Flexible(
                  child: Text(
                    RawWidgetsLocalizations.of(context).searchFailedMessage,
                    style: t.bodySmall.c(so.foregroundColor ?? t.foreground),
                  ),
                ),
              ],
            ),
            MinimalButton(
              onPressed: retry,
              variant: MinimalButtonVariant.secondary,
              size: MinimalButtonSize.small,
              child: Text(MinimalLocalizations.of(context).tryAgain),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cell(BuildContext context, RawDataGridCell<R> cell) {
    final t = context.minimalTheme;
    final RawDataGridCell(:column, :states, :text, :depth) = cell;
    final so = _styleAt(t, states), room = _room(context, so);
    final error = cell.errorText;
    final ground = error != null
        ? t.destructiveSubtle
        : so.backgroundColor ?? minimalBackgroundColor(context);
    final ink = so.foregroundColor ?? t.foreground;
    final isLeft = Directionality.of(context) == TextDirection.ltr;
    final selects = column.selectsRows;
    final child =
        cellBuilder?.call(context, cell) ??
        switch (cell.value) {
          final bool yes when cell.onChanged != null => ExcludeFocus(
            child: MinimalCheckbox(
              value: yes,
              semanticLabel: column.label,
              onChanged: cell.onChanged,
            ),
          ),
          true => MinimalGlyph(
            RawGlyph.check,
            size: so.iconSize ?? MinimalIconSize.i14,
            color: ink,
            semanticLabel: text,
          ),
          false => Semantics(label: text),
          _ => minimalCapLabel(
            Text(
              text,
              style: _type(t, so, column),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        };
    final box = Container(
      decoration: _ground(
        t,
        column.pinned,
        states,
        fill: _fill(t, ground, states),
        rule: so.rule(t.rule),
      ),
      padding: selects
          ? null
          : depth == null
          ? room
          : EdgeInsetsDirectional.only(end: isLeft ? room.right : room.left),
      alignment: selects
          ? Alignment.center
          : depth != null
          ? null
          : column.numeric
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: depth == null
          ? child
          : Row(
              children: [
                _arrow(
                  context,
                  before: (isLeft ? room.left : room.right) + _indent * depth,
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
    return error == null
        ? box
        : MinimalTooltip(
            message: error,
            child: CustomPaint(
              foregroundPainter: _Corner(t.destructive, atRight: isLeft),
              child: box,
            ),
          );
  }

  // Unless there is another by now.
  static void _takeAway(RawToastController? message) {
    if (message != null && !message.isReplaced) message.dismiss();
  }

  // Says that changes weren't saved: by now people may be elsewhere.
  void _refused(BuildContext context, List<RawDataGridRefusal<R>> refusals) {
    final words = RawWidgetsLocalizations.of(context), first = refusals.first;
    final isLost = first.error != null;
    final message = showMinimalSnackBar(
      context,
      [
        words.saveFailedMessage,
        if (refusals.length > 1)
          words.rowCountLabel(refusals.length)
        else if (!isLost)
          first.errorText,
      ].join(': '),
      actionLabel: isLost
          ? MinimalLocalizations.of(context).tryAgain
          : first.edit == null
          ? null
          : words.editButtonLabel,
      onAction: isLost ? controller.retry : first.edit,
    );
    unawaited(
      Future.wait([for (final refusal in refusals) refusal.settled])
          .then((_) => _takeAway(message)),
    );
  }

  // Says that rows are loaded for what people do, and then how it went.
  Future<void> _fetching(BuildContext context, RawDataGridFetch fetch) async {
    final words = RawWidgetsLocalizations.of(context),
        again = MinimalLocalizations.of(context).tryAgain;
    final rows = switch (fetch.rowCount) {
      final count? => words.rowCountLabel(count),
      null => null,
    };
    final busy = !fetch.isLoading
        ? null
        : minimalBusyMessage(context, [words.loadingLabel, ?rows].join(': '));
    final went = await fetch.result;
    if (!context.mounted) return;
    void say(String message, [String? action]) => showMinimalSnackBar(
      context,
      message,
      actionLabel: action,
      onAction: action == null ? null : fetch.again,
    );
    switch (went) {
      case RawDataGridFetchResult.done when fetch.copies:
        say(words.copiedLabel);
      case RawDataGridFetchResult.done || RawDataGridFetchResult.cancelled:
        _takeAway(busy);
      case RawDataGridFetchResult.late:
        // The press on the button is what the browser asks for.
        say(rows ?? words.loadingLabel, words.copyButtonLabel);
      case RawDataGridFetchResult.failed:
        say(words.searchFailedMessage, again);
      case RawDataGridFetchResult.tooMany:
        say(words.rowLimitLabel(RawDataGridFetch.rowLimit));
    }
  }

  // Hides the column whose heading was pressed, and shows and hides all others.
  void _chooseColumns(BuildContext heading, String id) {
    final words = RawWidgetsLocalizations.of(heading),
        choices = RawTableColumns.choicesOf(heading),
        box = heading.findRenderObject()! as RenderBox;
    String nameOf(RawTableColumnChoice choice) =>
        choice.column.label ?? choice.column.id;
    unawaited(
      showMinimalMenu(
        heading,
        anchor: box.localToGlobal(Offset.zero) & box.size,
        semanticLabel: words.tableMenuLabel,
        items: [
          for (final choice in choices)
            if (choice.column.id == id && choice.onPressed != null)
              MinimalMenuItem(
                words.tableMenuHideLabel(nameOf(choice)),
                onPressed: choice.onPressed,
              ),
          for (final (i, choice) in choices.indexed)
            MinimalMenuItem(
              nameOf(choice),
              selected: choice.shown,
              onPressed: choice.onPressed,
              startsGroup: i == 0,
            ),
          MinimalMenuItem(
            words.tableMenuShowAllLabel,
            onPressed: RawTableColumns.showAllOf(heading),
            startsGroup: true,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final target = minimalTapTargetHeight(context);
    // A finger needs to see what it drags; the pointer of a mouse changes.
    final finger = target >= 40;
    final header = math.max(minimalGrownHeight(context, _header), target);
    final apple = switch (defaultTargetPlatform) {
      TargetPlatform.macOS || TargetPlatform.iOS => true,
      _ => false,
    };
    final row = math.max(minimalGrownHeight(context, _row), target);
    final words = RawWidgetsLocalizations.of(context);
    SingleActivator? command(LogicalKeyboardKey key) =>
        finger ? null : SingleActivator(key, meta: apple, control: !apple);
    final canChange = onRowsChanged != null || controller.savesChanges;
    final grid = RawDataGrid<R>(
      controller: controller,
      semanticLabel: semanticLabel,
      rowExtent: row,
      headingExtent: header,
      layout: layout,
      onLayoutChanged: onLayoutChanged,
      onChooseColumns: _chooseColumns,
      motion: RawMotion.timed(duration: t.motion.slow, curve: t.motion.curve),
      selectionExtent: _boxes(context),
      edgeExtent: finger ? 24 : 7,
      edgeBuilder: !finger
          ? null
          : (context, states) => Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Container(
                width: 3,
                height: 16,
                margin: const EdgeInsetsDirectional.only(end: 4),
                decoration: ShapeDecoration(
                  shape: const StadiumBorder(),
                  color: states.contains(WidgetState.dragged)
                      ? t.ring
                      : t.borderStrong,
                ),
              ),
            ),
      headingBuilder: _heading,
      cellBuilder: _cell,
      summaryBuilder: _summary,
      placeholderBuilder: _placeholder,
      failureBuilder: (context, _, retry) => _failure(context, retry, row: row),
      rangeBuilder: (context, states) => DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(
            color: states.contains(WidgetState.focused)
                ? t.ring
                : t.borderStrong,
            width: t.focusWidth,
          ),
        ),
      ),
      handleBuilder: (context) => Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: t.ring,
          border: Border.all(color: t.background, width: 2),
        ),
      ),
      onRowsChanged: onRowsChanged,
      onLeftOut: (count) =>
          showMinimalSnackBar(context, words.valuesLeftOutLabel(count)),
      onFetch: (fetch) => unawaited(_fetching(context, fetch)),
      onRefused: (refusals) => _refused(context, refusals),
      editorBuilder: (context, editor) => _editor(context, editor, row),
      focusNode: focusNode,
      autofocus: autofocus,
    );
    return minimalContextMenuOf(
      label: semanticLabel ?? MinimalLocalizations.of(context).moreActions,
      region: semanticLabel,
      items: [
        if (canChange)
          MinimalMenuItem(
            words.cutButtonLabel,
            onPressed: () => unawaited(controller.cut()),
            shortcut: command(LogicalKeyboardKey.keyX),
          ),
        MinimalMenuItem(
          words.copyButtonLabel,
          onPressed: () => unawaited(controller.copy()),
          shortcut: command(LogicalKeyboardKey.keyC),
        ),
        if (canChange) ...[
          MinimalMenuItem(
            words.pasteButtonLabel,
            onPressed: () => unawaited(controller.paste()),
            shortcut: command(LogicalKeyboardKey.keyV),
          ),
          MinimalMenuItem(
            words.clearButtonTooltip,
            onPressed: controller.clear,
            shortcut: finger
                ? null
                : const SingleActivator(LogicalKeyboardKey.delete),
            startsGroup: true,
          ),
        ],
      ],
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          grid,
          PositionedDirectional(
            top: header,
            start: 0,
            end: 0,
            child: ListenableBuilder(
              listenable: controller,
              builder: (context, _) => controller.rowCount > 0
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.all(MinimalSpacing.s16),
                      child: Text(
                        MinimalLocalizations.of(context).noRows,
                        style: t.bodySmall.c(t.mutedForeground),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// The mark of a cell with something wrong, as in a spreadsheet: also for those who
// don't see the red.
class _Corner extends CustomPainter {
  const _Corner(this.color, {required this.atRight});

  final Color color;
  final bool atRight;

  static const double _side = 8;

  @override
  void paint(Canvas canvas, Size size) {
    final edge = atRight ? size.width : 0.0, to = atRight ? -_side : _side;
    canvas.drawPath(
      Path()
        ..moveTo(edge, 0)
        ..lineTo(edge + to, 0)
        ..lineTo(edge, _side)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_Corner old) =>
      color != old.color || atRight != old.atRight;
}
