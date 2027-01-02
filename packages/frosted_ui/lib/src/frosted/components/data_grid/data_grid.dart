/// A table of thousands of rows that people arrange, copy from and type in.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../glyphs.dart';
import '../../parts/cap.dart';
import '../../parts/face.dart';
import '../../parts/keys.dart';
import '../../parts/menu_wake.dart';
import '../../parts/panel.dart';
import '../../parts/solid.dart';
import '../../parts/styled.dart';
import '../../parts/words.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../command/command.dart';
import '../marks/marks.dart';
import '../raise/raise.dart';
import '../toast.dart';

/// A table of thousands of rows that scrolls down under its headings and
/// sideways. For some dozens of rows use a [FrostedDataTable].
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
/// FrostedDataGrid<({String payee, double amount})>(
///   controller: payments,
///   semanticLabel: 'Payments',
/// )
/// ```
class FrostedDataGrid<R extends Object> extends StatefulWidget {
  /// A grid of the rows in [controller].
  const FrostedDataGrid({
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

  /// Builds a cell in place of its text, such as a [FrostedTag]; return null for
  /// a cell with its text. A yes or no shows a check mark without it, or a
  /// [FrostedCheckbox] where people can change it.
  final Widget? Function(BuildContext context, RawDataGridCell<R> cell)?
  cellBuilder;

  /// The focus of the grid; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it comes, if nothing else has it.
  final bool autofocus;

  /// Its style, over [FrostedComponentThemes.table], for its surface, its size,
  /// its text and its icons.
  ///
  /// Also uses `overlayColor`.
  final FrostedStyle? style;

  @override
  State<FrostedDataGrid<R>> createState() => _FrostedDataGridState<R>();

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
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}

class _FrostedDataGridState<R extends Object>
    extends State<FrostedDataGrid<R>> {
  late FrostedThemeData _theme;
  late TextStyle _words;
  late TextStyle _figures;
  late double _row;
  // Whether a finger needs more room, and to see what it drags.
  late bool _finger;

  static const double _side = FrostedSpacing.s12;
  static const EdgeInsets _sides = EdgeInsets.symmetric(horizontal: _side);

  // How much further in each level of a tree and of groups is.
  static const double _indent = FrostedSpacing.s16;

  // For what lies over other cells: nothing shows through.
  Color get _opaque => _theme.materials.slab.opaque;

  // A cell's background with its lines. It is as clear as the glass of the whole
  // grid: nothing scrolls away behind a pinned column.
  Widget _ground({
    required Color? fill,
    required Set<WidgetState> states,
    RawDataGridPin? pinned,
    bool hasLine = true,
    AlignmentGeometry alignment = Alignment.center,
    EdgeInsetsGeometry padding = EdgeInsets.zero,
    List<Widget> over = const [],
    Widget? child,
  }) {
    final colors = _theme.colorScheme;
    // As round as the frame over it.
    final isLit = fill == _theme.glass.fillHigh;
    final isMoved = states.contains(WidgetState.dragged);
    final moved = isMoved
        ? BorderSide(color: colors.borderStrong)
        : BorderSide.none;
    final box = DecoratedBox(
      decoration: BoxDecoration(
        color: isMoved
            ? Color.alphaBlend(_theme.glass.tint, _opaque)
            : isLit
            ? null
            : fill,
        border: BorderDirectional(
          bottom: hasLine ? BorderSide(color: colors.border) : BorderSide.none,
          start: moved,
          end: moved,
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: isLit ? fill : null,
          borderRadius: BorderRadius.circular(_corner),
        ),
        child: Padding(
          padding: padding,
          child: Align(alignment: alignment, child: child),
        ),
      ),
    );
    final hasShadow = !isMoved && states.contains(WidgetState.scrolledUnder);
    if (!hasShadow && over.isEmpty) return box;
    final isEnd = pinned == RawDataGridPin.end;
    final shade = _theme.isDark
        ? const Color(0x66000000)
        : colors.textPrimary.withValues(alpha: .1);
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        box,
        if (hasShadow)
          PositionedDirectional(
            top: 0,
            bottom: 0,
            start: isEnd ? -_shadow : null,
            end: isEnd ? null : -_shadow,
            width: _shadow,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: isEnd
                        ? AlignmentDirectional.centerEnd
                        : AlignmentDirectional.centerStart,
                    end: isEnd
                        ? AlignmentDirectional.centerStart
                        : AlignmentDirectional.centerEnd,
                    colors: [shade, shade.withValues(alpha: 0)],
                  ),
                ),
              ),
            ),
          ),
        ...over,
      ],
    );
  }

  static const double _shadow = 8;

  AlignmentGeometry _sideOf(RawDataGridColumn<R> column) => column.numeric
      ? AlignmentDirectional.centerEnd
      : AlignmentDirectional.centerStart;

  TextStyle _type(RawDataGridColumn<R> column) =>
      column.numeric ? _figures : _words;

  Widget _said(String text, TextStyle style, {String? semanticsLabel}) =>
      frostedCapCentred(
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
    final t = _theme, colors = t.colorScheme;
    final isOver =
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed);
    return _ground(
      fill: t.glass.tint,
      states: states,
      pinned: column.pinned,
      over: [
        // Where people can drag it.
        if (isOver &&
            !states.contains(WidgetState.dragged) &&
            !_finger &&
            widget.onLayoutChanged != null &&
            column.resizable)
          PositionedDirectional(
            top: FrostedSpacing.s10,
            bottom: FrostedSpacing.s10,
            end: 0,
            width: FrostedStrokes.hairline,
            child: ColoredBox(color: colors.borderStrong),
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
              spacing: FrostedSpacing.s4,
              children: [
                Flexible(
                  child: RawCapCenter(
                    capHeightFactor: frostedSansCap,
                    child: frostedText(
                      context,
                      column.labelWidget ?? Text(column.label),
                      t.textTheme.labelSmall.semibold.c(
                        isOver || sort != null
                            ? colors.textPrimary
                            : colors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (column.sortable)
                  FrostedGlyph(
                    switch (sort) {
                      null => RawGlyph.sortable,
                      RawSortDirection.ascending => RawGlyph.sortAscending,
                      RawSortDirection.descending => RawGlyph.sortDescending,
                    },
                    size: MediaQuery.textScalerOf(context).scale(14),
                    color: sort == null
                        ? colors.textTertiary
                        : colors.textPrimary,
                  ),
              ],
            ),
    );
  }

  // The box of a selected row, as in a [FrostedDataTable]. The whole cell takes a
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
                child: FrostedCheckbox(
                  style: _checkStyle,
                  value: value,
                  tristate: true,
                  semanticLabel: '',
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  // With a mouse the rows are lower, and the checks smaller.
  FrostedStyle? get _checkStyle => _finger
      ? null
      : const FrostedStyle(fixedSize: WidgetStatePropertyAll(Size.square(20)));

  // A checkbox that takes no keyboard, with room round it to press.
  Widget _check({
    required bool isOn,
    required String semanticLabel,
    required ValueChanged<bool?> onChanged,
  }) {
    final room = Size.square(_finger ? 44 : 24);
    return RawTapTargetScope(
      targets: RawTapTargets(touch: room, pointer: room),
      child: ExcludeFocus(
        child: FrostedCheckbox(
          style: _checkStyle,
          value: isOn,
          semanticLabel: semanticLabel,
          onChanged: onChanged,
        ),
      ),
    );
  }

  // One with the focus stands on the brighter glass, as what is chosen does.
  Color? _fill(Set<WidgetState> states, {bool isRowSelected = false}) =>
      isRowSelected || states.contains(WidgetState.selected)
      ? _theme.colorScheme.accentSubtle
      : states.contains(WidgetState.focused)
      ? _theme.glass.fillHigh
      : states.contains(WidgetState.hovered)
      ? _theme.glass.tint
      : null;

  // The chevron that opens a group or a row of a tree, with the space before it. A
  // row that holds nothing keeps the space, so that all names stand in a line.
  Widget _opener({
    required int depth,
    required bool isOpen,
    required VoidCallback? onTap,
  }) {
    final size = MediaQuery.textScalerOf(context).scale(FrostedIconSize.i16),
        before = _side + _indent * depth,
        // A finger has 40 before the name.
        after = _finger
            ? math.max(FrostedSpacing.s12, 40 - _side - size)
            : FrostedSpacing.s8;
    final sign = SizedBox(
      width: before + size + after,
      height: double.infinity,
      child: onTap == null
          ? null
          : Padding(
              padding: EdgeInsetsDirectional.only(start: before, end: after),
              child: Center(
                child: FrostedGlyph(
                  isOpen ? RawGlyph.expand : RawGlyph.chevronEnd,
                  size: size,
                  color: isOpen
                      ? _theme.colorScheme.textPrimary
                      : _theme.colorScheme.textTertiary,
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
    final colors = _theme.colorScheme, error = cell.errorText;
    final style = error == null ? _type(column) : _type(column).c(colors.over);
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
              child: FrostedGlyph(
                RawGlyph.check,
                size: FrostedIconSize.i16,
                color: style.color,
              ),
            ),
            false => Semantics(label: text),
            _ => _said(text, style),
          };
    if (error != null) {
      // Numbers still end in a line.
      final sign = FrostedGlyph(
        RawGlyph.error,
        size: FrostedIconSize.i16,
        color: colors.over,
      );
      child = Row(
        spacing: FrostedSpacing.s8,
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
          : colors.overTint,
      states: states,
      pinned: column.pinned,
      alignment: align,
      padding: column.selectsRows
          ? EdgeInsets.zero
          : depth == null
          ? _sides
          : const EdgeInsetsDirectional.only(end: _side),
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
    return error == null ? box : FrostedTooltip(message: error, child: box);
  }

  // A cell of a group's line, or of the line with the totals.
  Widget _summary(BuildContext context, RawDataGridSummary<R> summary) {
    final RawDataGridSummary(:column, :states, :label, :text) = summary;
    final t = _theme, words = RawWidgetsLocalizations.of(context);
    final isFoot = summary.groupedBy == null;
    // A sum that is wider than its column is smaller, never cut.
    final total = text.isEmpty
        ? null
        : FittedBox(
            fit: BoxFit.scaleDown,
            child: _said(text, _type(column).semibold),
          );
    final line = label == null
        ? null
        : Row(
            spacing: FrostedSpacing.s8,
            children: [
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isFoot)
                      // In a line with the names, not with the boxes before them.
                      SizedBox(width: _side + (column.selectsRows ? _boxes : 0))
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
                  FrostedPartContentStyle.textStyleOf(
                    context,
                    t.textTheme.labelMedium.tabular.c(
                      t.colorScheme.textSecondary,
                    ),
                  ),
                  semanticsLabel: words.rowCountLabel(summary.rowCount),
                ),
              if (total != null) ...[const Spacer(), total],
            ],
          );
    final cell = _ground(
      fill: states.contains(WidgetState.selected)
          ? _fill(states)
          : !isFoot && states.contains(WidgetState.hovered)
          ? Color.alphaBlend(t.glass.tint, t.glass.tint)
          : t.glass.tint,
      states: states,
      pinned: column.pinned,
      hasLine: !isFoot,
      // Over the line of the last row.
      over: [
        if (isFoot)
          Positioned(
            left: 0,
            right: 0,
            top: -1,
            height: FrostedStrokes.hairline,
            child: ColoredBox(color: t.colorScheme.borderStrong),
          ),
      ],
      alignment: line != null ? Alignment.center : _sideOf(column),
      padding: line == null
          ? _sides
          : const EdgeInsetsDirectional.only(end: _side),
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
                decoration: ShapeDecoration(
                  color: _theme.colorScheme.textPrimary.withValues(alpha: .08),
                  shape: const StadiumBorder(),
                ),
              ),
            ),
    );
  }

  // In place of the first row that couldn't be loaded, and as high.
  Widget _failure(BuildContext context, Object _, VoidCallback retry) {
    final colors = _theme.colorScheme,
        words = RawWidgetsLocalizations.of(context);
    return Container(
      constraints: BoxConstraints(minHeight: _row),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.border)),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: _side,
        vertical: FrostedSpacing.s2,
      ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: Wrap(
          spacing: FrostedSpacing.s16,
          runSpacing: FrostedSpacing.s8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: FrostedSpacing.s8,
              children: [
                FrostedGlyph(
                  RawGlyph.error,
                  size: FrostedIconSize.i16,
                  color: colors.over,
                ),
                Flexible(child: Text(words.searchFailedMessage, style: _words)),
              ],
            ),
            FrostedButton.glass(
              size: FrostedButtonSize.small,
              onPressed: retry,
              child: Text(words.retryButtonLabel),
            ),
          ],
        ),
      ),
    );
  }

  // A card over the cell. The words stand where they do in the cell. Several lines
  // and what is wrong go over the rows below.
  Widget _editor(BuildContext context, RawDataGridEditor<R> editor) {
    final t = _theme, error = editor.errorText, column = editor.column;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _opaque,
        borderRadius: BorderRadius.circular(_corner),
        boxShadow: t.shadows.menu,
        border: Border.all(
          color: error == null ? t.colorScheme.textPrimary : t.colorScheme.over,
          width: _frame,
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
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: FrostedSpacing.s4,
                  ),
                  child: frostedCapCentredEntry(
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
                padding: const EdgeInsets.only(bottom: FrostedSpacing.s10),
                child: Text(
                  error,
                  textAlign: column.numeric ? TextAlign.end : null,
                  style: t.textTheme.bodySmall.line(15.6).c(t.colorScheme.over),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static const double _frame = 1.5;
  double get _corner => _theme.corner(RawCorner.extraSmall, 6);

  void _say(RawDataGridMessage message) {
    if (RawToaster.maybeOf(context) == null) return;
    final isLoading = message.kind == RawDataGridMessageKind.loading;
    final action = message.actionLabel;
    final shown = FrostedToast.show(
      context,
      Text(message.text),
      tone: switch (message.kind) {
        RawDataGridMessageKind.loading => FrostedTone.quiet,
        RawDataGridMessageKind.success => FrostedTone.success,
        RawDataGridMessageKind.info => FrostedTone.info,
        RawDataGridMessageKind.warning => FrostedTone.warning,
        RawDataGridMessageKind.error => FrostedTone.danger,
      },
      icon: isLoading ? const Icon(FrostedGlyphs.pending) : null,
      actionLabel: action == null ? null : Text(action),
      onAction: message.onAction,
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
  Widget _edge(BuildContext context, Set<WidgetState> states) {
    final isDragged = states.contains(WidgetState.dragged);
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: !isDragged && !_finger
          ? null
          : Container(
              width: 2,
              height: isDragged ? null : 20,
              margin: isDragged
                  ? null
                  : const EdgeInsetsDirectional.only(end: FrostedSpacing.s4),
              decoration: ShapeDecoration(
                color: isDragged
                    ? _theme.colorScheme.textPrimary
                    : _theme.colorScheme.borderStrong,
                shape: const StadiumBorder(),
              ),
            ),
    );
  }

  // The columns are all checked at first: each has only its mark, not the lit
  // plate of one that is chosen out of a menu.
  Widget _menuRow(
    BuildContext context,
    RawMenuEntry item,
    List<RawMenuEntry> items,
    Set<WidgetState> states,
  ) {
    final shortcut = item.shortcut;
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 168, maxWidth: 240),
      child: FrostedPanelRow(
        label: item.labelWidget ?? Text(item.label),
        states: states,
        leading: item.checked ?? false
            ? FrostedGlyph(
                RawGlyph.check,
                size: FrostedChromeMetrics.menuItemGlyph,
                color: _theme.colorScheme.textPrimary,
              )
            : null,
        checkable: items.any((other) => other.checked != null),
        followsPointer: true,
        isDestructiveAction: item.isDestructiveAction,
        trailing: shortcut == null ? null : FrostedKeys(shortcut),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [widget.style, FrostedTheme.of(context).components.table],
    child: Builder(builder: _buildPart),
  );

  Widget _buildPart(BuildContext context) {
    final controller = widget.controller;
    final t = _theme = context.frostedTheme, colors = t.colorScheme;
    _words = FrostedPartContentStyle.textStyleOf(
      context,
      t.textTheme.titleMedium.c(colors.textPrimary),
    );
    _figures = _words.tabular;
    final targets = RawTapTargets.of(context);
    _finger = targets.inputOn() == RawInput.touch;
    final line =
        MediaQuery.textScalerOf(context).scale(_words.fontSize!) *
        (_words.height ?? 1.25);
    _row = math
        .max(
          math.max(
            t.controlHeights.atDensity(t.density).medium,
            line + FrostedSpacing.s16,
          ),
          targets.sizeOn().height,
        )
        .roundToDouble();
    final motion = FrostedMotion.of(context);
    FrostedLastInput.watch();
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
      motion: RawMotion.timed(duration: motion.base, curve: motion.curve),
      selectionExtent: _boxes,
      edgeExtent: _finger ? 24 : 8,
      edgeBuilder: _edge,
      headingBuilder: _heading,
      cellBuilder: _cell,
      summaryBuilder: _summary,
      placeholderBuilder: _placeholder,
      failureBuilder: _failure,
      emptyBuilder: (context, text) => Center(
        child: Padding(
          padding: const EdgeInsets.all(FrostedSpacing.s16),
          child: Text(text, style: _words.c(colors.textSecondary)),
        ),
      ),
      rangeBuilder: (context, states) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_corner),
          border: Border.all(
            color: states.contains(WidgetState.focused)
                ? colors.textPrimary
                : colors.textTertiary,
            width: _frame,
          ),
        ),
      ),
      handleBuilder: (context) => Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          color: colors.textPrimary,
          shape: BoxShape.circle,
          border: Border.all(color: _opaque, width: 2),
        ),
      ),
      onRowsChanged: widget.onRowsChanged,
      onMessage: _say,
      editorBuilder: _editor,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
    );
    return RawDataGridMenu<R>(
      controller: controller,
      isEditable: widget.onRowsChanged != null || controller.savesChanges,
      semanticLabel: widget.semanticLabel,
      motion: RawMotion.timed(duration: motion.fast, curve: motion.curve),
      itemBuilder: _menuRow,
      dividerBuilder: frostedMenuDivider,
      surfaceBuilder: frostedMenuSurface,
      builder: (context, chooseColumns) => FrostedGlass(
        material: FrostedMaterial.paint,
        radius: BorderRadius.circular(
          t.corner(RawCorner.large, FrostedCorners.r18),
        ),
        color: frostedWash(context, t.glass.fill),
        ring: t.glass.edge,
        clipChild: true,
        child: grid(context, chooseColumns),
      ),
    );
  }
}
