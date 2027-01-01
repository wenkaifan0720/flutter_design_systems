/// The data table, scroll area, split view, carousel, reorderable list, swipe
/// actions, pull to refresh and the tree.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'choices.dart' show LacquerCheckIndicator;
import 'feedback.dart' show LacquerSpinner;
import 'corners.dart';
import 'focus_lines.dart';
import 'plate.dart';
import 'spring_value.dart';
import 'states.dart';
import 'words_fit.dart';
import 'theme.dart';
import 'wide_focus.dart';
import 'wayfinding.dart' show LacquerPageDots, LacquerPagination;

/// The background of a row in a table or a tree, [chosen] from 0 to 1.
LacquerPlate _rowPlate(
  LacquerThemeData theme,
  LacquerStateValues v,
  double chosen, {
  bool lines = true,
}) {
  final c = theme.colors;
  return LacquerPlate(
    shape: lacquerShape(theme, RawCorner.extraSmall),
    colors: c,
    fill: chosen > 0
        ? c.chosen.withValues(alpha: chosen.clamp(0.0, 1.0))
        : null,
    overlay: lacquerPlateOverlay(
      v,
      c.text,
      metal: c.metal,
      sheen: theme.ornament.polish,
    ),
    lines: c.accent,
    // A whole row's lines are a wide part's ([LacquerWideLines]).
    linesT: lines ? v.focus : 0,
    linesInset: 4,
    stroke: theme.stroke,
  );
}

/// A card without decoration, for a table or a list.
Widget _quietCard(
  LacquerThemeData theme,
  Widget child, {
  BorderSide? side,
  RawCorners? corners,
  OutlinedBorder? shape,
  BorderRadiusGeometry? borderRadius,
}) {
  final frame = lacquerShape(
    theme,
    RawCorner.medium,
    side: BorderSide(color: theme.colors.line, width: theme.stroke),
    styleSide: side,
    corners: corners,
    shape: shape,
    borderRadius: borderRadius,
  );
  final bare = lacquerShape(
    theme,
    RawCorner.medium,
    corners: corners,
    shape: shape,
    borderRadius: borderRadius,
  );
  // The line is drawn over what the card holds, so that a row's plate never
  // covers it where it turns a corner.
  return DecoratedBox(
    decoration: ShapeDecoration(color: theme.colors.surface, shape: bare),
    child: DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: ShapeDecoration(shape: frame),
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: bare),
        child: child,
      ),
    ),
  );
}

Widget _hairline(LacquerThemeData theme, {double indent = 0}) => Padding(
  padding: EdgeInsetsDirectional.only(start: indent),
  child: SizedBox(
    height: theme.stroke,
    child: ColoredBox(color: theme.colors.line),
  ),
);

/// A column of a [LacquerDataTable].
class LacquerDataColumn<R> extends RawDataColumn<R> {
  /// A column with the heading [label]. It can be sorted when it has a
  /// [sortKey].
  const LacquerDataColumn({
    required super.id,
    required super.label,
    super.sortKey,
    super.numeric,
    this.flex = 1,
  });

  /// Its share of the width of the table.
  final int flex;
}

/// The rows of a [LacquerDataTable], with their sorting, filter, page and
/// selection. Dispose it yourself.
class LacquerTableController<R> extends RawDataTableController<R> {
  /// A controller over [rows] in [columns].
  LacquerTableController({
    required super.rows,
    required List<LacquerDataColumn<R>> super.columns,
    super.rowKey,
    super.pageSize,
    super.filter,
  });
}

/// A table whose rows can be sorted, selected, filtered and paged. With
/// [detailBuilder] a row opens to show more.
///
/// When it is too narrow for its text, it scrolls to the side.
///
/// ```dart
/// LacquerDataTable<({String title, int pages})>(
///   controller: controller,
///   cellBuilder: (context, book, column) =>
///       Text(column == 'title' ? book.title : '${book.pages}'),
/// )
/// ```
class LacquerDataTable<R> extends StatelessWidget {
  /// A table with the rows of [controller].
  const LacquerDataTable({
    super.key,
    required this.controller,
    required this.cellBuilder,
    this.selectable = true,
    this.onActivate,
    this.detailBuilder,
    this.empty,
    this.style,
  });

  /// The rows and columns, with their sorting, selection and page.
  final LacquerTableController<R> controller;

  /// Builds a cell.
  ///
  /// A [Text] has the style of the table, and the columns are made wide enough
  /// for it.
  ///
  /// ```dart
  /// LacquerDataTable<String>(controller: table, cellBuilder: (context, title, column) => Text(column == 'title' ? title : '${title.length}'))
  /// ```
  final Widget Function(BuildContext context, R row, String columnId)
  cellBuilder;

  /// Whether rows can be selected.
  final bool selectable;

  /// Called with a row on Enter, or when it is pressed if rows can't be
  /// selected.
  final ValueChanged<R>? onActivate;

  /// Builds what a row shows below it when it is opened; null for a row that
  /// can't be opened.
  final Widget? Function(BuildContext context, R row)? detailBuilder;

  /// Shown when there is no row; "No results" in the app's language when null.
  final Widget? empty;

  /// Its style, over [LacquerThemeData.dataTableStyle], then
  /// [LacquerThemeData.tableStyle].
  ///
  /// Doesn't use `backgroundColor` and `iconSize`. Also uses `iconColor`.
  final LacquerStyle? style;

  static const double _box = 48;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final layered = RawStyleOf([
      style,
      theme.dataTableStyle,
      theme.tableStyle,
    ], const {});
    final words = RawWidgetsLocalizations.of(context);
    int flex(RawDataColumn<R> col) => (col as LacquerDataColumn<R>).flex;
    final pad =
        layered.padding(Directionality.of(context)) ??
        const EdgeInsets.symmetric(
          horizontal: LacquerSpacing.medium,
          vertical: LacquerSpacing.medium,
        );
    TextStyle headStyle(bool sorted) =>
        t.label.copyWith(color: sorted ? c.text : c.textMuted);
    TextStyle cellStyle(RawDataColumn<R> column) => t.body
        .copyWith(
          color: layered.foregroundColor ?? c.text,
          fontFeatures: column.numeric
              ? const [FontFeature.tabularFigures()]
              : null,
        )
        .merge(layered.textStyle);
    Widget mark(bool? value) => IgnorePointer(
      child: LacquerCheckIndicator(value: value, states: const {}),
    );
    final body = t.body
        .copyWith(color: layered.foregroundColor ?? c.text)
        .merge(layered.textStyle);
    // The chevrons' column, at the rows' start: a finger's width.
    final chevrons = detailBuilder == null
        ? 0.0
        : RawTapTargets.of(context).touch.width;
    Widget table({double? width}) => RawDataTable<R>(
      controller: controller,
      selectable: selectable,
      onActivate: onActivate,
      detailBuilder: detailBuilder,
      viewportWidth: width,
      // As a disclosure unrolls what it holds.
      motion: const RawMotion.timed(
        duration: Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      ),
      // Under its row, along a string of brass that runs down from the chevron: it
      // starts where the row's words do.
      detailRowBuilder: (context, row, detail, animation) => SizeTransition(
        sizeFactor: animation,
        alignment: Alignment.topCenter,
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: LacquerSpacing.tight + (chevrons - theme.stroke) / 2,
            end: LacquerSpacing.medium + LacquerSpacing.tight,
            bottom: LacquerSpacing.medium,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: BorderDirectional(
                start: BorderSide(color: c.metal, width: theme.stroke),
              ),
            ),
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start:
                    (chevrons + theme.stroke) / 2 +
                    (selectable ? _box - 4 : 0) +
                    pad.resolve(Directionality.of(context)).left,
                top: LacquerSpacing.tight,
                bottom: LacquerSpacing.tight,
              ),
              child: SizedBox(
                width: double.infinity,
                child: DefaultTextStyle.merge(style: body, child: detail),
              ),
            ),
          ),
        ),
      ),
      headerBuilder: (context, column, sort, states) => LacquerStateSprings(
        states: states,
        builder: (context, v, _) => CustomPaint(
          painter: LacquerPlatePainter(
            _rowPlate(theme, v, 0),
            Directionality.of(context),
          ),
          // A heading sorts on a tap: a finger's height on every input, so
          // the heading row keeps one height.
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: RawTapTargets.of(context).touch.height,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: LacquerSpacing.medium,
                vertical: LacquerSpacing.small,
              ),
              child: Row(
                mainAxisAlignment: column.numeric
                    ? MainAxisAlignment.end
                    : MainAxisAlignment.start,
                children: [
                  Flexible(
                    child: Text(
                      upperCaseFor(
                        column.label,
                        Localizations.maybeLocaleOf(context),
                      ),
                      semanticsLabel: column.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: headStyle(sort != null),
                    ),
                  ),
                  // Only the column the rows are sorted by carries an arrow.
                  if (column.sortable && sort != null) ...[
                    const SizedBox(width: LacquerSpacing.tight),
                    lacquerGlyph(
                      context,
                      switch (sort) {
                        RawSortDirection.ascending => RawGlyph.sortAscending,
                        RawSortDirection.descending => RawGlyph.sortDescending,
                      },
                      size: 14,
                      color: layered.iconColor ?? c.accent,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
      headerRowBuilder: (context, cells) {
        final page = controller.pageSelection;
        // In as the rows' plates are, so that names and cells stand in one line.
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: LacquerSpacing.tight),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (chevrons > 0) SizedBox(width: chevrons),
                if (selectable)
                  RawButton(
                    onPressed: controller.pageRows.isEmpty
                        ? null
                        : controller.togglePage,
                    semanticLabel: words.selectedLabel,
                    // A checkbox, not a button, as Flutter's Checkbox reads.
                    role: RawButtonRole.checkbox,
                    checked: page == RawDataTableSelection.all,
                    builder: (context, states, _) => LacquerStateSprings(
                      states: states,
                      builder: (context, v, _) => CustomPaint(
                        painter: LacquerPlatePainter(
                          _rowPlate(theme, v, 0),
                          Directionality.of(context),
                        ),
                        child: SizedBox(
                          // As wide as a row's, so that box stands over box
                          // and name over cell.
                          width: _box - 4,
                          child: Center(
                            child: mark(switch (page) {
                              RawDataTableSelection.all => true,
                              RawDataTableSelection.some => null,
                              RawDataTableSelection.none => false,
                            }),
                          ),
                        ),
                      ),
                    ),
                  ),
                for (final (i, cellWidget) in cells.indexed)
                  Expanded(
                    flex: flex(controller.columns[i]),
                    child: cellWidget,
                  ),
              ],
            ),
          ),
        );
      },
      cellBuilder: (context, row, column) => Padding(
        padding: pad,
        child: lacquerText(
          cellBuilder(context, row, column.id),
          textAlign: column.numeric ? TextAlign.end : TextAlign.start,
          style: cellStyle(column),
        ),
      ),
      rowBuilder: (context, row, cells) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _hairline(theme),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: LacquerSpacing.tight,
              vertical: 2,
            ),
            child: LacquerStateSprings(
              states: row.states,
              selected: row.selected,
              builder: (context, v, child) => CustomPaint(
                painter: LacquerPlatePainter(
                  _rowPlate(theme, v, v.select, lines: false),
                  Directionality.of(context),
                ),
                foregroundPainter: LacquerWideLines(
                  theme.colors.accent,
                  v.focus,
                  inset: 4,
                ),
                child: child,
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (chevrons > 0)
                      SizedBox(
                        width: chevrons,
                        child: switch (row.toggleExpanded) {
                          null => null,
                          final toggle => _RowChevron(
                            isOpen: row.isExpanded,
                            onTap: toggle,
                          ),
                        },
                      ),
                    if (selectable)
                      ExcludeSemantics(
                        child: SizedBox(
                          width: _box - 4,
                          child: Center(child: mark(row.selected)),
                        ),
                      ),
                    for (final (i, cellWidget) in cells.indexed)
                      Expanded(
                        flex: flex(controller.columns[i]),
                        // A number stands at its column's end, under its
                        // heading; words at the start.
                        child: Align(
                          alignment: controller.columns[i].numeric
                              ? AlignmentDirectional.centerEnd
                              : AlignmentDirectional.centerStart,
                          widthFactor: 1,
                          child: cellWidget,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => lacquerSized(
        layered,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            _quietCard(
              theme,
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: LacquerSpacing.small,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LayoutBuilder(
                      builder: (context, box) {
                        final least =
                            _least(context, headStyle, cellStyle) + chevrons;
                        if (!box.hasBoundedWidth || box.maxWidth >= least) {
                          return table();
                        }
                        // Scrolled sideways, what is inside a row stays in view.
                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: SizedBox(
                            width: least,
                            child: table(width: box.maxWidth),
                          ),
                        );
                      },
                    ),
                    if (controller.pageRows.isEmpty) ...[
                      _hairline(theme),
                      Padding(
                        padding: const EdgeInsets.all(LacquerSpacing.regular),
                        child: lacquerText(
                          empty ?? Text(words.noResultsLabel),
                          style: t.secondary.copyWith(color: c.textMuted),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              side: layered.side,
              corners: layered.corners,
              shape: layered.shape,
              borderRadius: layered.borderRadius,
            ),
            if (controller.pageSize != null && controller.pageCount > 1) ...[
              const SizedBox(height: LacquerSpacing.medium),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: LacquerSpacing.medium,
                runSpacing: LacquerSpacing.small,
                children: [
                  Text(
                    selectable && controller.selectedCount > 0
                        ? words.selectedRowCountTitle(controller.selectedCount)
                        : words.positionLabel(
                            controller.page + 1,
                            controller.pageCount,
                          ),
                    style: t.secondary.copyWith(color: c.textMuted),
                  ),
                  LacquerPagination(
                    page: controller.page + 1,
                    pageCount: controller.pageCount,
                    onPageChanged: (p) => controller.goToPage(p - 1),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  // The least width that keeps every heading on its line and every cell's
  // words whole: narrower, the table scrolls sideways.
  double _least(
    BuildContext context,
    TextStyle Function(bool sorted) headStyle,
    TextStyle Function(RawDataColumn<R> column) cellStyle,
  ) {
    final columns = controller.columns;
    final shares = columns.fold(
      0,
      (sum, col) => sum + (col as LacquerDataColumn<R>).flex,
    );
    final rows = controller.pageRows;
    var least = 0.0;
    for (final col in columns) {
      final sorted = controller.sortOf(col.id) != null;
      final head =
          lacquerWidestWord(
            context,
            [upperCaseFor(col.label, Localizations.maybeLocaleOf(context))],
            headStyle(sorted),
            whole: true,
          ) +
          (sorted ? LacquerSpacing.tight + 14 : 0);
      final words = lacquerWidestWord(context, [
        for (final row in rows)
          ?lacquerTextOf(cellBuilder(context, row, col.id)),
      ], cellStyle(col));
      final need = math.max(head, words) + 2 * LacquerSpacing.medium;
      least = math.max(
        least,
        need * shares / math.max(1, (col as LacquerDataColumn<R>).flex),
      );
    }
    return least + (selectable ? _box : 0) + 2 * LacquerSpacing.tight;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('selectable', value: selectable, ifTrue: 'selectable'))
      ..add(ObjectFlagProperty.has('detailBuilder', detailBuilder));
  }
}

// The chevron at a row's start, which turns down as the row opens: an icon
// button's plate under the pointer. The row itself says whether it is open, and
// opens by the arrow keys.
class _RowChevron extends StatefulWidget {
  const _RowChevron({required this.isOpen, required this.onTap});

  final bool isOpen;
  final VoidCallback onTap;

  @override
  State<_RowChevron> createState() => _RowChevronState();
}

class _RowChevronState extends State<_RowChevron> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final turn = Directionality.of(context) == TextDirection.rtl
        ? -math.pi / 2
        : math.pi / 2;
    return ExcludeSemantics(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: widget.onTap,
          child: Center(
            child: SizedBox.square(
              dimension: 32,
              child: LacquerStateSprings(
                states: {
                  if (_hovered) WidgetState.hovered,
                  if (_pressed) WidgetState.pressed,
                },
                builder: (context, v, child) => CustomPaint(
                  painter: LacquerPlatePainter(
                    LacquerPlate(
                      shape: lacquerShape(theme, RawCorner.extraSmall),
                      colors: c,
                      overlay: lacquerPlateOverlay(
                        v,
                        c.text,
                        metal: c.metal,
                        sheen: theme.ornament.polish,
                      ),
                    ),
                    Directionality.of(context),
                  ),
                  child: child,
                ),
                child: Center(
                  child: LacquerSpringValue(
                    value: widget.isOpen ? 1 : 0,
                    spring: theme.motion.toggleSpring,
                    builder: (context, t, child) =>
                        Transform.rotate(angle: turn * t, child: child),
                    child: lacquerGlyph(
                      context,
                      RawGlyph.chevronEnd,
                      size: 18,
                      color: widget.isOpen ? c.accent : c.textMuted,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A scroll view with a scroll bar that can be dragged.
///
/// The arrow keys, Page Up and Page Down scroll it while it has the focus.
///
/// ```dart
/// LacquerScrollArea(
///   controller: controller,
///   child: ListView(controller: controller, children: const [Text('Notes')]),
/// )
/// ```
class LacquerScrollArea extends StatelessWidget {
  /// A scroll bar for [child].
  const LacquerScrollArea({
    super.key,
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.semanticLabel,
    this.style,
  });

  /// The controller of [child]. Give the scroll view the same one.
  final ScrollController controller;

  /// The scroll view.
  final Widget child;

  /// The direction it scrolls in.
  final Axis axis;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style. The theme has none for it.
  ///
  /// `backgroundColor` is for the bar that is dragged, `sideColor` for the line
  /// below it. Doesn't use `foregroundColor`, `textStyle` and `iconSize`. Also
  /// uses `sideColor`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final across = axis == Axis.horizontal;
    final look = RawStyleOf([style], const {});
    final rail = look.side;
    return lacquerSized(
      look,
      RawScrollArea(
        controller: controller,
        axis: axis,
        semanticLabel: semanticLabel,
        thickness: 10,
        trackBuilder: (context, thumb) => AnimatedOpacity(
          opacity: thumb.visible ? 1 : 0,
          duration: const Duration(milliseconds: 160),
          child: Center(
            child: SizedBox(
              width: across ? null : rail?.width ?? theme.stroke,
              height: across ? rail?.width ?? theme.stroke : null,
              child: ColoredBox(color: rail?.color ?? look.sideColor ?? c.line),
            ),
          ),
        ),
        thumbBuilder: (context, thumb) {
          final held = thumb.states.contains(WidgetState.pressed);
          final near = thumb.states.contains(WidgetState.hovered);
          return AnimatedOpacity(
            opacity: thumb.visible ? 1 : 0,
            duration: const Duration(milliseconds: 160),
            child: Padding(
              padding:
                  look.padding(Directionality.of(context)) ??
                  EdgeInsets.symmetric(
                    horizontal: across ? 0 : 2,
                    vertical: across ? 2 : 0,
                  ),
              child: DecoratedBox(
                // The thumb: a 3 radius, or the style's outline.
                decoration: switch (RawStyleOf([
                      style,
                    ], thumb.states).backgroundColor ??
                    c.metal.withValues(
                      alpha: held
                          ? 1
                          : near
                          ? 0.85
                          : 0.6,
                    )) {
                  final ink
                      when look.shape != null ||
                          look.borderRadius != null ||
                          look.corners != null =>
                    ShapeDecoration(
                      color: ink,
                      shape: lacquerShape(
                        theme,
                        RawCorner.extraSmall,
                        corners: look.corners,
                        shape: look.shape,
                        borderRadius: look.borderRadius,
                      ),
                    ),
                  final ink => BoxDecoration(
                    color: ink,
                    borderRadius: BorderRadius.circular(3),
                  ),
                },
              ),
            ),
          );
        },
        frameBuilder: (context, states, area) => LacquerFocusLines(
          focused: states.contains(WidgetState.focused),
          child: area,
        ),
        child: child,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Axis>('axis', axis))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

/// Two panes with a line between them that can be dragged, or moved with the
/// arrow keys.
///
/// ```dart
/// LacquerSplitView(first: const Text('Shelves'), second: const Text('Poetry'))
/// ```
class LacquerSplitView extends StatelessWidget {
  /// Two panes, side by side or below each other.
  const LacquerSplitView({
    super.key,
    required this.first,
    required this.second,
    this.axis = Axis.horizontal,
    this.initialFraction = 0.5,
    this.minFirst = 120,
    this.minSecond = 120,
    this.onChanged,
    this.semanticLabel,
    this.style,
  });

  /// The pane at the start, or at the top.
  final Widget first;

  /// The pane at the end, or at the bottom.
  final Widget second;

  /// Whether the panes are side by side or below each other.
  final Axis axis;

  /// The share of the first pane at the beginning, from 0 to 1.
  final double initialFraction;

  /// The least width of the first pane, or its least height.
  final double minFirst;

  /// The least width of the second pane, or its least height.
  final double minSecond;

  /// Called with the first pane's new share.
  final ValueChanged<double>? onChanged;

  /// The name of the line for a screen reader; "Resize" in the app's language
  /// when null.
  final String? semanticLabel;

  /// Its style. The theme has none for it.
  ///
  /// `sideColor` is for the line, `backgroundColor` for its handle. Doesn't use
  /// `foregroundColor`, `textStyle` and `iconSize`. Also uses `sideColor`.
  final LacquerStyle? style;

  static const double _reach = 16;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final line = theme.stroke;
    // Nothing a tap reaches sits under the line's reach.
    final clear = (_reach - line) / 2;
    final across = axis == Axis.horizontal;
    final look = RawStyleOf([style], const {});
    final dir = Directionality.of(context);
    // The room round each pane: the style's padding, else clear of the
    // line's reach.
    final room = look.padding(dir);
    return lacquerSized(
      look,
      RawSplitView(
        first: Padding(
          padding:
              room ??
              (across
                  ? EdgeInsetsDirectional.only(end: clear)
                  : EdgeInsets.only(bottom: clear)),
          child: first,
        ),
        second: Padding(
          padding:
              room ??
              (across
                  ? EdgeInsetsDirectional.only(start: clear)
                  : EdgeInsets.only(top: clear)),
          child: second,
        ),
        axis: axis,
        initialFraction: initialFraction,
        minFirst: minFirst,
        minSecond: minSecond,
        onChanged: onChanged,
        semanticLabel:
            semanticLabel ??
            RawWidgetsLocalizations.of(context).splitViewHandleLabel,
        dividerThickness: look.side?.width ?? line,
        hitExtent: _reach,
        dividerBuilder: (context, states, axis) {
          final along = axis == Axis.horizontal;
          final held = states.contains(WidgetState.pressed);
          final touch = RawTapTargets.of(context).inputOn() == RawInput.touch;
          final shown =
              touch ||
              held ||
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.focused);
          return Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: ColoredBox(
                  color:
                      look.side?.color ??
                      RawStyleOf([style], states).sideColor ??
                      c.line,
                ),
              ),
              OverflowBox(
                maxWidth: along ? 14 : 48,
                maxHeight: along ? 48 : 14,
                child: AnimatedOpacity(
                  opacity: shown ? 1 : 0,
                  duration: const Duration(milliseconds: 120),
                  child: LacquerFocusLines(
                    focused: states.contains(WidgetState.focused),
                    reach: 1,
                    child: SizedBox(
                      width: along ? 14 : 48,
                      height: along ? 48 : 14,
                      child: Center(
                        child: SizedBox(
                          width: along ? 4 : 36,
                          height: along ? 36 : 4,
                          child: DecoratedBox(
                            // The grip: a 2 radius, or the style's outline.
                            decoration: switch (RawStyleOf([
                                  style,
                                ], states).backgroundColor ??
                                (held ? c.metalLight : c.metal)) {
                              final ink
                                  when look.shape != null ||
                                      look.borderRadius != null ||
                                      look.corners != null =>
                                ShapeDecoration(
                                  color: ink,
                                  shape: lacquerShape(
                                    theme,
                                    RawCorner.extraSmall,
                                    corners: look.corners,
                                    shape: look.shape,
                                    borderRadius: look.borderRadius,
                                  ),
                                ),
                              final ink => BoxDecoration(
                                color: ink,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Axis>('axis', axis))
      ..add(DoubleProperty('initialFraction', initialFraction))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

/// Slides, such as pictures or cards, that are turned with a swipe, with the
/// buttons and marks below, or with the arrow keys.
///
/// ```dart
/// LacquerCarousel(
///   itemCount: 3,
///   itemBuilder: (context, i) => Center(child: Text('LacquerPlate ${i + 1}')),
/// )
/// ```
class LacquerCarousel extends StatelessWidget {
  /// A carousel with [itemCount] slides.
  const LacquerCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.aspectRatio = 16 / 9,
    this.semanticLabel,
    this.controller,
    this.onPageChanged,
    this.style,
  });

  /// The number of slides.
  final int itemCount;

  /// Builds a slide.
  final IndexedWidgetBuilder itemBuilder;

  /// The width of a slide divided by its height.
  final double aspectRatio;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Turns the slides from outside; null creates one. Dispose it yourself.
  ///
  /// ```dart
  /// LacquerCarousel(
  ///   controller: pager,
  ///   itemCount: 3,
  ///   itemBuilder: (context, index) => Text('Photo $index'),
  /// )
  /// ```
  final RawCarouselController? controller;

  /// Called with the index of the slide when it changes.
  final ValueChanged<int>? onPageChanged;

  /// Its style, for the frame round a slide. The theme has none for it.
  ///
  /// Doesn't use `foregroundColor`, `padding`, `textStyle` and `iconSize`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style], const {});
    final words = RawWidgetsLocalizations.of(context);
    final shape = lacquerShape(
      theme,
      RawCorner.medium,
      side: BorderSide(color: c.metal, width: theme.stroke),
      styleSide: layered.side,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    return lacquerSized(
      layered,
      RawCarousel(
        itemCount: itemCount,
        itemBuilder: itemBuilder,
        semanticLabel: semanticLabel,
        onPageChanged: onPageChanged,
        controller: controller,
        layoutBuilder: (context, viewport, controls) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: aspectRatio,
              child: LacquerWideFocusLines(
                focused: controls.focused,
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: ShapeDecoration(shape: shape),
                  child: ClipPath(
                    clipper: ShapeBorderClipper(shape: shape),
                    child: ColoredBox(
                      color: layered.backgroundColor ?? c.sunk,
                      child: viewport,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: LacquerSpacing.medium),
            Row(
              children: [
                LacquerIconButton(
                  onPressed: controls.previous,
                  semanticLabel: words.previousPageTooltip,
                  icon: lacquerGlyph(context, RawGlyph.chevronStart),
                ),
                Expanded(
                  child: Center(
                    child: LacquerPageDots(
                      pageCount: controls.count,
                      page: controls.page,
                      onPageChanged: controls.goToPage,
                    ),
                  ),
                ),
                LacquerIconButton(
                  onPressed: controls.next,
                  semanticLabel: words.nextPageTooltip,
                  icon: lacquerGlyph(context, RawGlyph.chevronEnd),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RawCarouselController>(
        'controller',
        controller,
        defaultValue: null,
      ),
    );
    properties
      ..add(IntProperty('itemCount', itemCount))
      ..add(DoubleProperty('aspectRatio', aspectRatio));
  }
}

/// A list whose rows the user can put in another order, with the handle of a
/// row or with the arrow keys.
///
/// It doesn't change your list: do that in [onReorder].
///
/// ```dart
/// LacquerReorderableList<String>(
///   items: const ['Woolf', 'Rilke'],
///   onReorder: (from, to) {},
///   labelOf: (s) => s,
///   itemBuilder: (context, s) => Text(s),
/// )
/// ```
class LacquerReorderableList<T extends Object> extends StatelessWidget {
  /// A list of [items] put in order by hand.
  const LacquerReorderableList({
    super.key,
    required this.items,
    required this.onReorder,
    required this.itemBuilder,
    required this.labelOf,
    this.shrinkWrap = true,
    this.style,
  });

  /// The items, in their order.
  final List<T> items;

  /// Called when a row is moved, with its index `from` and the index `to` that
  /// it is now before.
  final void Function(int from, int to) onReorder;

  /// Builds the content of a row, after its handle.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// The name of a row for a screen reader.
  final String Function(T item) labelOf;

  /// Whether it sizes to its rows (inside another scroll).
  final bool shrinkWrap;

  /// Its style. The theme has none for it.
  ///
  /// `backgroundColor`, `side` and `shadows` are for the row that is dragged.
  /// Also uses `iconColor`, `depth` and `shadows`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style], const {});
    final rowHeight = LacquerTheme.of(context).metrics.controlHeight + 8;
    return lacquerSized(
      layered,
      _quietCard(
        theme,
        RawReorderableList<T>(
          items: items,
          onReorder: onReorder,
          labelOf: labelOf,
          shrinkWrap: shrinkWrap,
          // The row a drag holds lifts off the card on a raised panel.
          proxyDecorator: (child, index, animation) => AnimatedBuilder(
            animation: animation,
            builder: (context, _) => DecoratedBox(
              decoration: RawShapeDecoration(
                color: layered.backgroundColor ?? c.raised,
                shape: lacquerShape(
                  theme,
                  RawCorner.small,
                  side: BorderSide(color: c.metal, width: theme.stroke),
                  styleSide: layered.side,
                  corners: layered.corners,
                  shape: layered.shape,
                  borderRadius: layered.borderRadius,
                ),
                shadows: [
                  for (final s in lacquerShadows(layered, [
                    BoxShadow(
                      color: const Color(0xFF000000).withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]))
                    s.copyWith(
                      color: s.color.withValues(
                        alpha: s.color.a * animation.value,
                      ),
                    ),
                ],
              ),
              child: _LiftedRow(child: child),
            ),
          ),
          itemBuilder: (context, item, reorder) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (reorder.index > 0)
                _RowLine(child: _hairline(theme, indent: 48)),
              DefaultTextStyle(
                style: theme.textTheme.body
                    .copyWith(color: layered.foregroundColor ?? c.text)
                    .merge(layered.textStyle),
                child: ConstrainedBox(
                  constraints: lacquerConstraints(
                    layered,
                    minHeight: rowHeight,
                  ),
                  child: Padding(
                    padding:
                        layered.padding(Directionality.of(context)) ??
                        EdgeInsets.zero,
                    child: Row(
                      children: [
                        reorder.buildHandle(
                          // The keyboard's focus: the brass lines either
                          // side of the grip.
                          (context, states, grip) => LacquerFocusLines(
                            focused: states.contains(WidgetState.focused),
                            inset: 8,
                            reach: 0.5,
                            child: grip!,
                          ),
                          child: MouseRegion(
                            cursor: SystemMouseCursors.grab,
                            child: SizedBox(
                              width: 48,
                              height: rowHeight,
                              child: lacquerGlyph(
                                context,
                                RawGlyph.dragHandle,
                                size: layered.iconSize ?? 20,
                                color: layered.iconColor ?? c.textMuted,
                              ),
                            ),
                          ),
                        ),
                        Expanded(child: itemBuilder(context, item)),
                        const SizedBox(width: LacquerSpacing.regular),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        side: layered.side,
        corners: layered.corners,
        shape: layered.shape,
        borderRadius: layered.borderRadius,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

// The row that is lifted out of a [LacquerReorderableList].
class _LiftedRow extends InheritedWidget {
  const _LiftedRow({required super.child});

  @override
  bool updateShouldNotify(_LiftedRow oldWidget) => false;
}

// The line above a row of a [LacquerReorderableList]. It stays in the list as the row is
// lifted.
class _RowLine extends StatelessWidget {
  const _RowLine({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Visibility.maintain(
    visible: context.dependOnInheritedWidgetOfExactType<_LiftedRow>() == null,
    child: child,
  );
}

/// An action of a [LacquerSwipeRow].
@immutable
class LacquerSwipeAction {
  /// An action labelled [label].
  const LacquerSwipeAction({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
  });

  /// The label.
  final Widget label;

  /// Called when pressed.
  final VoidCallback onPressed;

  /// An icon above the label.
  final Widget? icon;

  /// Whether the action destroys something, such as deleting. It then has the
  /// colour of errors.
  final bool isDestructiveAction;

  @override
  String toString() => 'LacquerSwipeAction($label)';
}

/// A row with actions behind it, which a swipe to the side shows; a long swipe
/// calls the outermost one right away.
///
/// Not everybody finds them, so put them in another place too.
///
/// ```dart
/// LacquerSwipeRow(
///   endActions: [
///     LacquerSwipeAction(
///       label: const Text('Remove'),
///       isDestructiveAction: true,
///       onPressed: () {},
///     ),
///   ],
///   child: const LacquerListTile(title: Text('Orlando')),
/// )
/// ```
class LacquerSwipeRow extends StatelessWidget {
  /// [child] with actions behind it.
  const LacquerSwipeRow({
    super.key,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
    this.style,
  });

  /// The row.
  final Widget child;

  /// The actions that a swipe toward the end shows.
  final List<LacquerSwipeAction> startActions;

  /// The actions that a swipe toward the start shows.
  final List<LacquerSwipeAction> endActions;

  /// The style of its actions. The theme has none for them.
  ///
  /// An action with [LacquerSwipeAction.isDestructiveAction] keeps its own
  /// colours. Doesn't use `side`, `minimumSize`, `maximumSize` and `fixedSize`.
  /// Also uses `sideColor`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    RawSwipeAction wrap(LacquerSwipeAction a) => RawSwipeAction(
      label: lacquerTextOf(a.label) ?? '',
      onPressed: a.onPressed,
      isDestructiveAction: a.isDestructiveAction,
      data: a,
    );
    return ClipRect(
      child: RawSwipeActions(
        motion: RawMotion.spring(
          dampingRatio: LacquerMotion.of(context).panelSpring.dampingRatio,
          stiffness: LacquerMotion.of(context).panelSpring.stiffness,
        ),
        startActions: [for (final a in startActions) wrap(a)],
        endActions: [for (final a in endActions) wrap(a)],
        actionExtent: 88,
        actionBuilder: (context, action, details) {
          final a = action.data! as LacquerSwipeAction;
          final layered = RawStyleOf([style], details.states);
          final fill = a.isDestructiveAction
              ? c.danger
              : layered.backgroundColor ?? c.lacquer;
          final ink = a.isDestructiveAction
              ? c.onDanger
              : layered.foregroundColor ?? c.onLacquer;
          return Padding(
            padding:
                layered.padding(Directionality.of(context)) ??
                const EdgeInsets.all(LacquerSpacing.tight),
            child: LacquerStateSprings(
              states: details.states,
              builder: (context, v, _) => CustomPaint(
                painter: LacquerPlatePainter(
                  LacquerPlate(
                    shape: lacquerShape(
                      theme,
                      RawCorner.extraSmall,
                      corners: layered.corners,
                      shape: layered.shape,
                      borderRadius: layered.borderRadius,
                    ),
                    colors: c,
                    fill: fill,
                    edge: layered.sideColor ?? c.metal,
                    stroke: theme.stroke,
                    overlay: lacquerPlateOverlay(
                      v,
                      ink,
                      metal: c.metal,
                      sheen: theme.ornament.polish,
                      fill: fill,
                    ),
                    lines: ink,
                    linesT: v.focus,
                    linesInset: 4,
                  ),
                  Directionality.of(context),
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (a.icon case final glyph?)
                        IconTheme.merge(
                          data: IconThemeData(
                            size: layered.iconSize ?? 20,
                            color: ink,
                          ),
                          child: glyph,
                        ),
                      lacquerText(
                        a.label,
                        maxLines: 1,
                        style: theme.textTheme.secondary
                            .copyWith(color: ink, fontWeight: FontWeight.w500)
                            .merge(layered.textStyle),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
        child: child,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('startActions', startActions.length))
      ..add(IntProperty('endActions', endActions.length))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

/// Loads a list again when it is pulled down from its top.
///
/// ```dart
/// LacquerPullToRefresh(
///   onRefresh: () async {},
///   child: ListView(children: const [Text('Today')]),
/// )
/// ```
class LacquerPullToRefresh extends StatelessWidget {
  /// [child], refreshed by [onRefresh].
  const LacquerPullToRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
    this.style,
  });

  /// Loads the list again. The spinner shows until it completes.
  final Future<void> Function() onRefresh;

  /// The scroll view.
  final Widget child;

  /// The style of the disc with the spinner. The theme has none for it.
  ///
  /// Doesn't use `foregroundColor`, `padding` and `textStyle`. Also uses
  /// `iconColor` and `sideColor`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style], const {});
    return RawRefreshIndicator(
      onRefresh: onRefresh,
      indicatorBuilder: (context, details) {
        final armed = details.mode == RawRefreshIndicatorMode.armed;
        final done = details.mode == RawRefreshIndicatorMode.done;
        final turning = details.mode == RawRefreshIndicatorMode.refresh;
        return SizedBox(
          height: details.extent,
          child: ClipRect(
            // It grows with the pull, whole: in less than its height it would be
            // pressed flat.
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.all(LacquerSpacing.small),
                  child: SizedBox.fromSize(
                    size: lacquerSizeOf(layered, const Size.square(40)),
                    child: DecoratedBox(
                      decoration: switch (layered.side ??
                          BorderSide(
                            color: armed || done || turning
                                ? layered.sideColor ?? c.metal
                                : c.line,
                            width: theme.stroke,
                          )) {
                        // A disc, or the style's outline.
                        final ring
                            when layered.shape != null ||
                                layered.borderRadius != null ||
                                layered.corners != null =>
                          ShapeDecoration(
                            color: layered.backgroundColor ?? c.raised,
                            shape: lacquerShape(
                              theme,
                              RawCorner.full,
                              styleSide: ring,
                              corners: layered.corners,
                              shape: layered.shape,
                              borderRadius: layered.borderRadius,
                            ),
                          ),
                        final ring => BoxDecoration(
                          color: layered.backgroundColor ?? c.raised,
                          shape: BoxShape.circle,
                          border: Border.fromBorderSide(ring),
                        ),
                      },
                      child: Center(
                        child: turning
                            ? const LacquerSpinner(size: 22)
                            : Transform.rotate(
                                angle: done
                                    ? 0
                                    : math.pi *
                                          details.progress.clamp(0.0, 1.0),
                                child: lacquerGlyph(
                                  context,
                                  done ? RawGlyph.check : LacquerGlyph.pull,
                                  size: layered.iconSize ?? 20,
                                  color: armed || done
                                      ? layered.iconColor ?? c.accent
                                      : c.textMuted,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      child: child,
    );
  }
}

/// The items of a [LacquerTree], and which of them are open and selected.
/// Dispose it yourself.
class LacquerTreeController<T extends Object> extends RawTreeController<T> {
  /// A controller with [roots], whose children [childrenOf] gives.
  LacquerTreeController({
    required super.roots,
    required super.childrenOf,
    super.expanded,
  });
}

/// A list of items inside items, such as folders and files, which can be opened
/// and closed.
///
/// The arrow keys move through it. Right opens an item and Left closes it.
///
/// ```dart
/// LacquerTree<String>(controller: controller, labelOf: (node) => node)
/// ```
class LacquerTree<T extends Object> extends StatelessWidget {
  /// A tree of the items in [controller].
  const LacquerTree({
    super.key,
    required this.controller,
    required this.labelOf,
    this.labelBuilder,
    this.iconOf,
    this.onActivate,
    this.semanticLabel,
    this.style,
  });

  /// The items, and which of them are open and selected.
  final LacquerTreeController<T> controller;

  /// The text of an item. A screen reader reads it, and typing finds it.
  final String Function(T node) labelOf;

  /// Builds an item's label, in place of the text of [labelOf].
  ///
  /// ```dart
  /// LacquerTree<String>(controller: shelves, labelOf: (shelf) => shelf, labelBuilder: (context, shelf) => Text.rich(TextSpan(text: shelf)))
  /// ```
  final Widget Function(BuildContext context, T node)? labelBuilder;

  /// The icon of an item; null for none.
  final Widget? Function(T node)? iconOf;

  /// Called with an item when the user presses Enter on it, or presses one
  /// without children.
  final ValueChanged<T>? onActivate;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [LacquerThemeData.treeStyle].
  ///
  /// Uses only `foregroundColor`, `iconColor`, `sideColor`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle` and `iconSize`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final still = rawReduceMotionOf(context);
    return RawTree<T>(
      controller: controller,
      labelOf: labelOf,
      onActivate: onActivate,
      semanticLabel: semanticLabel,
      rowBuilder: (context, item) {
        final icon = iconOf?.call(item.row.node);
        final layered = RawStyleOf(
          [style, theme.treeStyle],
          {...item.states, if (item.selected) WidgetState.selected},
        );
        final ink = layered.foregroundColor ?? c.text;
        // Every row, leaf or not, is the same height, its plate the whole
        // row's: 40, or the words' line and the same 18 around them once
        // larger words need more. The depth only moves where the plate
        // starts.
        final body = theme.textTheme.body;
        final line =
            MediaQuery.textScalerOf(context).scale(body.fontSize ?? 15) *
            (body.height ?? 1.45);
        return lacquerTarget(
          layered,
          SizedBox(
            height: lacquerConstraints(
              layered,
              minHeight: math.max(
                theme.metrics.controlHeight - 4,
                (line + 18).ceilToDouble(),
              ),
            ).minHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var d = 0; d < item.row.depth; d++)
                  SizedBox(
                    width: 22,
                    child: Center(
                      child: SizedBox(
                        width: theme.stroke,
                        height: double.infinity,
                        child: ColoredBox(color: layered.sideColor ?? c.line),
                      ),
                    ),
                  ),
                Expanded(
                  child: LacquerStateSprings(
                    states: item.states,
                    selected: item.selected,
                    builder: (context, v, child) => CustomPaint(
                      painter: LacquerPlatePainter(
                        _rowPlate(theme, v, v.select, lines: false),
                        Directionality.of(context),
                      ),
                      foregroundPainter: LacquerWideLines(
                        theme.colors.accent,
                        v.focus,
                        inset: 4,
                      ),
                      child: child,
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 32,
                          child: item.hasChildren
                              ? MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  child: GestureDetector(
                                    onTap: item.toggle,
                                    behavior: HitTestBehavior.opaque,
                                    // Closed, it points along the line; open,
                                    // down at what it holds.
                                    child: Center(
                                      child: AnimatedRotation(
                                        turns: item.expanded
                                            ? 0
                                            : (rtl ? 0.25 : -0.25),
                                        duration: still
                                            ? Duration.zero
                                            : const Duration(milliseconds: 180),
                                        curve: Curves.easeOutCubic,
                                        child: lacquerGlyph(
                                          context,
                                          RawGlyph.expand,
                                          size: layered.iconSize ?? 18,
                                          color:
                                              layered.iconColor ?? c.textMuted,
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                              : null,
                        ),
                        if (icon != null) ...[
                          IconTheme.merge(
                            data: IconThemeData(
                              size: layered.iconSize ?? 18,
                              color: ink,
                            ),
                            child: icon,
                          ),
                          const SizedBox(width: LacquerSpacing.small),
                        ],
                        Expanded(
                          child: lacquerText(
                            labelBuilder?.call(context, item.row.node) ??
                                Text(labelOf(item.row.node)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.body
                                .copyWith(
                                  color: ink,
                                  fontWeight: item.selected
                                      ? FontWeight.w500
                                      : FontWeight.w400,
                                )
                                .merge(layered.textStyle),
                          ),
                        ),
                        const SizedBox(width: LacquerSpacing.small),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
