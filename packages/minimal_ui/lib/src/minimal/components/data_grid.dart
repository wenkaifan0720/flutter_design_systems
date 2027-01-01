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
import 'menu.dart';
import 'toast.dart';

const double _header = 30;
const double _row = 32;

/// A table of thousands of rows that scrolls down under its headings and
/// sideways. For some dozens of rows use a [MinimalDataTable].
///
/// The [controller] holds the rows and the columns. A press on a heading sorts.
/// With [onLayoutChanged] people make columns wider, move them and hide them: a
/// right click on a heading, or a finger that holds it, opens the menu of
/// columns.
///
/// Tab reaches the grid once, and the arrows go from cell to cell. Shift with
/// the arrows selects several, as a mouse does that is dragged over them and as
/// the two dots do that a finger finds after a tap. Ctrl+C (Command+C on a Mac)
/// copies them for a spreadsheet, as does Copy in the menu of a right click or
/// of a held finger.
///
/// With [onRowsChanged] people change the columns that have `withValue`: they
/// type over a cell, open it with Enter, a double click or a second tap, and
/// paste from a spreadsheet. A message says how many values didn't fit.
///
/// It is as large as it may be, so give it a height.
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
  /// only to read. See [RawDataGrid.onRowsChanged].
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
  }) {
    final over = states.contains(WidgetState.scrolledUnder),
        moved = states.contains(WidgetState.dragged);
    final strong = rule.copyWith(color: t.borderStrong);
    return BoxDecoration(
      color: fill,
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
    final sorted = sort != null;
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
      padding: _room(context, so),
      alignment: column.numeric
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Row(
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

  Widget _cell(BuildContext context, RawDataGridCell<R> cell) {
    final t = context.minimalTheme;
    final RawDataGridCell(:column, :states, :text) = cell;
    final so = _styleAt(t, states);
    final ground = so.backgroundColor ?? minimalBackgroundColor(context);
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
    final ink = so.foregroundColor ?? t.foreground;
    return Container(
      decoration: _ground(
        t,
        column.pinned,
        states,
        fill: fill,
        rule: so.rule(t.rule),
      ),
      padding: _room(context, so),
      alignment: column.numeric
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child:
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
          },
    );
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
    final grid = RawDataGrid<R>(
      controller: controller,
      semanticLabel: semanticLabel,
      rowExtent: row,
      headingExtent: header,
      layout: layout,
      onLayoutChanged: onLayoutChanged,
      onChooseColumns: _chooseColumns,
      motion: RawMotion.timed(duration: t.motion.slow, curve: t.motion.curve),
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
      editorBuilder: (context, editor) => _editor(context, editor, row),
      focusNode: focusNode,
      autofocus: autofocus,
    );
    return minimalContextMenuOf(
      label: semanticLabel ?? MinimalLocalizations.of(context).moreActions,
      items: [
        if (onRowsChanged != null)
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
        if (onRowsChanged != null) ...[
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
