/// Claymorphism's data table, scroll area, split view, carousel, reorderable
/// list, swipe rows, pull to refresh and tree.
library;

import 'shared/corners.dart';

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'choices.dart' show ClayCheckMark;
import 'feedback.dart' show ClaySpinner;
import 'fonts.dart';
import 'shared/menu.dart' show ClayChevronPainter;
import 'shared/spring.dart';
import 'shared/words_fit.dart';
import 'lists.dart' show ClayGroove;
import 'surface.dart';
import 'theme.dart';
import 'wayfinding.dart' show ClayPageDots, ClayPagination;
import 'shared/glyph_slot.dart';
import 'shared/slot.dart';
import 'shared/mound.dart';

/// The surface of a row in a list: tinted if it is [chosen], and raised a
/// little under the mouse or with the keyboard focus.
ClaySurfaceDecoration _rowFace(
  ClayColors c,
  Set<WidgetState> states, {
  required bool chosen,
  required double radius,
  Color? fill,
}) {
  final pressed = states.contains(WidgetState.pressed);
  if (!chosen) {
    return clayMound(c, states, radius: radius).copyWith(
      focus: states.contains(WidgetState.focused) ? 1 : 0,
      focusColor: c.focus,
    );
  }
  final well = ClaySurfaceDecoration.well(
    c,
    color: fill ?? Color.lerp(c.well, c.accent, 0.2),
    radius: radius,
  );
  return well.copyWith(
    shadeOpacity: well.shadeOpacity * (pressed ? 1.2 : 0.8),
    focus: states.contains(WidgetState.focused) ? 1 : 0,
    focusColor: c.focus,
  );
}

/// A column of a [ClayDataTable].
class ClayDataColumn<R> extends RawDataColumn<R> {
  /// A column with [id] and [label].
  const ClayDataColumn({
    required super.id,
    required super.label,
    super.sortKey,
    super.numeric,
    this.flex = 1,
  });

  /// Its share of the width.
  final int flex;
}

/// The rows of a [ClayDataTable], with their sorting, filter, selection and
/// page. You create it and dispose it.
class ClayTableController<R> extends RawDataTableController<R> {
  /// A controller for [rows] and [columns].
  ClayTableController({
    required super.rows,
    required List<ClayDataColumn<R>> super.columns,
    super.rowKey,
    super.pageSize,
    super.filter,
  });
}

/// A table whose rows can be sorted, selected and shown in pages. A press on
/// the name of a column sorts by it, and with [detailBuilder] a row opens to
/// show more below it.
///
/// ```dart
/// ClayDataTable<({String name, int days})>(controller: controller, cell: (habit, column) => column == 'name' ? habit.name : '${habit.days} days')
/// ```
class ClayDataTable<R> extends StatelessWidget {
  /// A table with the rows of [controller].
  const ClayDataTable({
    super.key,
    required this.controller,
    required this.cell,
    this.cellBuilder,
    this.selectable = true,
    this.onActivate,
    this.detailBuilder,
    this.emptyText,
    this.style,
  });

  /// The rows and columns, with their sorting, selection and page.
  final ClayTableController<R> controller;

  /// The text of a cell, for a row and the id of a column. It shows if there is
  /// no [cellBuilder]; a screen reader always reads it.
  final String Function(R row, String columnId) cell;

  /// Builds the content of a cell, in place of the text from [cell].
  final Widget Function(BuildContext context, R row, String columnId)?
  cellBuilder;

  /// Whether rows can be selected.
  final bool selectable;

  /// Called with a row on Enter, or when it is pressed if rows can't be
  /// selected.
  final ValueChanged<R>? onActivate;

  /// Builds what shows below a row when it is open; null for a row that can't
  /// be opened. The [controller] knows which rows are open.
  final Widget? Function(BuildContext context, R row)? detailBuilder;

  /// The text when no row matches.
  final String? emptyText;

  /// The style; it overrides [ClayThemeData.dataTableStyle]. `backgroundColor`
  /// is for the card, and in the state selected for a selected row.
  ///
  /// Doesn't use `foregroundColor`.
  final ClayStyle? style;

  static const double _box = 48;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final words = RawWidgetsLocalizations.of(context);
    final layers = [style, theme.dataTableStyle];
    final frame = RawStyleOf(layers, const {});
    int flex(RawDataColumn<R> col) => (col as ClayDataColumn<R>).flex;
    // A cell's padding, and the sort arrow's and a cell's icons' size.
    final pad =
        frame.padding(Directionality.of(context)) ??
        const EdgeInsets.symmetric(
          horizontal: ClaySpacing.medium,
          vertical: ClaySpacing.medium,
        );
    final arrow = frame.iconSize ?? 14;
    final slab = clayStyledDecoration(
      ClaySurfaceDecoration.raised(
        c,
        color: frame.backgroundColor,
        radius: clayCornerRadius(theme, frame, RawCorner.large),
      ),
      theme,
      frame,
      RawCorner.large,
    );
    // Under a style's own outline the rows keep to the slab's corners, less
    // their inset (family rule 8); the look's rows keep their own.
    final rowCorner = clayOutlines(frame)
        ? clayNestedIn(
            ClaySurfaceDecoration.well(c),
            slab,
            const EdgeInsets.all(ClaySpacing.tight),
          )
        : null;
    TextStyle headStyle(bool sorted) => t.caption.copyWith(
      color: sorted ? c.text : c.textSecondary,
      fontWeight: FontWeight.w600,
      fontVariations: clayWeight(FontWeight.w600),
    );
    TextStyle cellStyle(RawDataColumn<R> column) => t.body
        .copyWith(
          color: c.text,
          fontFeatures: column.numeric
              ? const [FontFeature.tabularFigures()]
              : null,
        )
        .merge(frame.textStyle);
    Widget mark(bool? value) => IgnorePointer(
      child: SizedBox.square(
        dimension: 24,
        child: ClayCheckMark(value: value, states: const {}),
      ),
    );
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
      motion: theme.motion.lift,
      // Under its row a hollow opens, with what is inside lying in it.
      detailRowBuilder: (context, row, detail, animation) => SizeTransition(
        sizeFactor: animation,
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              ClaySpacing.small,
              ClaySpacing.hairline,
              ClaySpacing.small,
              ClaySpacing.small,
            ),
            child: ClaySurface(
              decoration: ClaySurfaceDecoration.well(
                c,
                radius: clayCornerBetween(theme, 12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(ClaySpacing.regular),
                child: DefaultTextStyle.merge(
                  style: t.body.copyWith(color: c.text).merge(frame.textStyle),
                  child: detail,
                ),
              ),
            ),
          ),
        ),
      ),
      headerBuilder: (context, column, sort, states) => AnimatedClaySurface(
        decoration: _rowFace(
          c,
          states,
          chosen: false,
          radius: clayCornerBetween(theme, 10),
        ),
        // A heading sorts on a tap: a finger's height (the touch floor) on
        // every input, so the heading row keeps one height.
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: RawTapTargets.of(context).touch.height,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ClaySpacing.medium,
              vertical: ClaySpacing.small,
            ),
            child: Row(
              mainAxisAlignment: column.numeric
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.start,
              children: [
                Flexible(
                  child: Text(
                    column.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: headStyle(sort != null),
                  ),
                ),
                // Only the column the rows are sorted by carries an arrow.
                if (column.sortable && sort != null) ...[
                  const SizedBox(width: ClaySpacing.tight),
                  clayGlyph(
                    context,
                    switch (sort) {
                      RawSortDirection.ascending => RawGlyph.sortAscending,
                      RawSortDirection.descending => RawGlyph.sortDescending,
                    },
                    size: arrow,
                    color: c.accentText,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      headerRowBuilder: (context, cells) {
        final page = controller.pageSelection;
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // In as the rows' plates are, so that the box, the names and the
              // cells stand in one line, clear of the slab's corner.
              SizedBox(width: math.max(ClaySpacing.tight, chevrons)),
              if (selectable)
                RawButton(
                  onPressed: controller.pageRows.isEmpty
                      ? null
                      : controller.togglePage,
                  semanticLabel: words.selectedLabel,
                  // A checkbox, not a button, as Flutter's Checkbox reads.
                  role: RawButtonRole.checkbox,
                  checked: page == RawDataTableSelection.all,
                  builder: (context, states, _) => AnimatedClaySurface(
                    decoration: _rowFace(
                      c,
                      states,
                      chosen: false,
                      radius: clayCornerBetween(theme, 10),
                    ),
                    child: SizedBox(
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
              for (final (i, cellWidget) in cells.indexed)
                Expanded(flex: flex(controller.columns[i]), child: cellWidget),
              // The rows' inset, so that a number ends under its heading.
              const SizedBox(width: ClaySpacing.tight),
            ],
          ),
        );
      },
      cellBuilder: (context, row, column) => Padding(
        padding: pad,
        child: switch (cellBuilder?.call(context, row, column.id)) {
          final own? => DefaultTextStyle.merge(
            style: cellStyle(column),
            textAlign: column.numeric ? TextAlign.end : TextAlign.start,
            child: IconTheme.merge(
              data: IconThemeData(
                color: cellStyle(column).color,
                size: frame.iconSize,
              ),
              child: Align(
                alignment: column.numeric
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                widthFactor: 1,
                child: own,
              ),
            ),
          ),
          null => Text(
            cell(row, column.id),
            textAlign: column.numeric ? TextAlign.end : TextAlign.start,
            style: cellStyle(column),
          ),
        },
      ),
      rowBuilder: (context, row, cells) {
        final layered = RawStyleOf(layers, {
          ...row.states,
          if (row.selected) WidgetState.selected,
        });
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ClayGroove(
              indent: ClaySpacing.small,
              endIndent: ClaySpacing.small,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: ClaySpacing.tight,
                vertical: 2,
              ),
              child: AnimatedClaySurface(
                decoration: _rowFace(
                  c,
                  row.states,
                  chosen: row.selected,
                  radius: rowCorner?.radius ?? clayCornerBetween(theme, 12),
                  fill: row.selected ? layered.backgroundColor : null,
                ).copyWith(shape: rowCorner?.shape),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (chevrons > 0)
                        SizedBox(
                          width: chevrons - ClaySpacing.tight,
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
        );
      },
    );
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => frame.constrain(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            ClaySurface(
              decoration: slab,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: ClaySpacing.small,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LayoutBuilder(
                      builder: (context, box) {
                        final least = _least(
                          context,
                          headStyle,
                          cellStyle,
                          pad.horizontal,
                          arrow,
                        );
                        if (!box.hasBoundedWidth || box.maxWidth >= least) {
                          return table();
                        }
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
                      const ClayGroove(
                        indent: ClaySpacing.small,
                        endIndent: ClaySpacing.small,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(ClaySpacing.regular),
                        child: Text(
                          emptyText ?? words.noResultsLabel,
                          style: t.secondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (controller.pageSize != null && controller.pageCount > 1) ...[
              const SizedBox(height: ClaySpacing.medium),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: ClaySpacing.medium,
                runSpacing: ClaySpacing.small,
                children: [
                  Text(
                    selectable && controller.selectedCount > 0
                        ? words.selectedRowCountTitle(controller.selectedCount)
                        : words.positionLabel(
                            controller.page + 1,
                            controller.pageCount,
                          ),
                    style: t.secondary,
                  ),
                  ClayPagination(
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
  // words whole (large text on a phone): narrower, the table scrolls
  // sideways rather than cut a heading or break a word.
  double _least(
    BuildContext context,
    TextStyle Function(bool sorted) headStyle,
    TextStyle Function(RawDataColumn<R> column) cellStyle,
    double across,
    double arrow,
  ) {
    final columns = controller.columns;
    final shares = columns.fold(
      0,
      (sum, col) => sum + (col as ClayDataColumn<R>).flex,
    );
    final rows = controller.pageRows;
    var least = 0.0;
    for (final col in columns) {
      // The heading, with room for its arrow while the rows sort by it.
      final sorted = controller.sortOf(col.id) != null;
      final head =
          clayWidestWord(context, [col.label], headStyle(sorted), whole: true) +
          (sorted ? ClaySpacing.tight + arrow : 0);
      final words = clayWidestWord(context, [
        for (final row in rows) cell(row, col.id),
      ], cellStyle(col));
      final need = math.max(head, words) + across;
      least = math.max(
        least,
        need * shares / math.max(1, (col as ClayDataColumn<R>).flex),
      );
    }
    // The check column, and a row's inset either side.
    return least +
        (selectable ? _box : 0) +
        (detailBuilder == null ? 0 : RawTapTargets.of(context).touch.width) +
        2 * ClaySpacing.tight;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('selectable', value: selectable, ifTrue: 'selectable'))
      ..add(ObjectFlagProperty.has('detailBuilder', detailBuilder));
  }
}

// The chevron at a row's start, which turns down as the row opens. The row
// itself says whether it is open, and opens by the arrow keys.
class _RowChevron extends StatefulWidget {
  const _RowChevron({required this.isOpen, required this.onTap});

  final bool isOpen;
  final VoidCallback onTap;

  @override
  State<_RowChevron> createState() => _RowChevronState();
}

class _RowChevronState extends State<_RowChevron> {
  bool _over = false;

  @override
  Widget build(BuildContext context) {
    final c = ClayTheme.of(context).colors;
    final turn = Directionality.of(context) == TextDirection.rtl ? 0.25 : -0.25;
    return ExcludeSemantics(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _over = true),
        onExit: (_) => setState(() => _over = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: Center(
            child: ClaySpring(
              target: widget.isOpen ? 0 : 1,
              builder: (context, shut) => Transform.rotate(
                angle: 2 * math.pi * turn * shut,
                child: SizedBox.square(
                  dimension: 20,
                  child: CustomPaint(
                    painter: ClayChevronPainter(
                      _over ? c.text : c.textSecondary,
                      0,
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

/// A scrolling area with a scroll bar, which shows while the area scrolls or a
/// mouse is over it. The arrow keys, Page Up and Page Down scroll it too.
///
/// ```dart
/// ClayScrollArea(controller: controller, child: ListView(controller: controller, children: const [Text('Notes')]))
/// ```
class ClayScrollArea extends StatelessWidget {
  /// A scroll area round [child], which scrolls with [controller].
  const ClayScrollArea({
    super.key,
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.semanticLabel,
    this.style,
  });

  /// The scroll controller. Give the same one to the scroll view in [child],
  /// and dispose it yourself.
  final ScrollController controller;

  /// The scrolling widget.
  final Widget child;

  /// Which way it scrolls.
  final Axis axis;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style; it overrides [ClayThemeData.scrollAreaStyle]. `backgroundColor`
  /// is for the scroll bar.
  ///
  /// Doesn't use `foregroundColor`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `iconSize`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.scrollAreaStyle];
    // The track's and the thumb's inset in their bar.
    final pad =
        RawStyleOf(layers, const {}).padding(Directionality.of(context)) ??
        const EdgeInsets.all(ClaySpacing.hairline);
    return RawScrollArea(
      controller: controller,
      axis: axis,
      semanticLabel: semanticLabel,
      thickness: 12,
      trackBuilder: (context, thumb) => AnimatedOpacity(
        opacity: thumb.visible ? 1 : 0,
        duration: const Duration(milliseconds: 160),
        child: Padding(
          padding: pad,
          child: ClaySurface(
            decoration: ClaySurfaceDecoration.well(
              c,
              color: Color.lerp(c.well, c.track, 0.25),
              radius: 4,
            ),
          ),
        ),
      ),
      thumbBuilder: (context, thumb) {
        final held = thumb.states.contains(WidgetState.pressed);
        final layered = RawStyleOf(layers, thumb.states);
        return AnimatedOpacity(
          opacity: thumb.visible ? 1 : 0,
          duration: const Duration(milliseconds: 160),
          child: Padding(
            padding: pad,
            // The thumb in the style's outline, line, depth and shadows.
            child: AnimatedClaySurface(
              decoration: clayStyledDecoration(
                ClaySurfaceDecoration.raised(
                  c,
                  color: layered.backgroundColor,
                  radius: 4,
                ).copyWith(elevation: 0.5),
                theme,
                layered,
                RawCorner.extraSmall,
              ).copyWith(press: held ? 1 : 0),
            ),
          ),
        );
      },
      // The focus rim keeps to the style's corners.
      frameBuilder: (context, states, area) => AnimatedClaySurface(
        decoration:
            ClaySurfaceDecoration.flat(
              c,
              radius: clayCornerRadius(
                theme,
                RawStyleOf(layers, states),
                RawCorner.medium,
                own: clayCornerBetween(theme, 12),
              ),
            ).copyWith(
              color: c.background.withValues(alpha: 0),
              shadowOpacity: 0,
              lightOpacity: 0,
              shadeOpacity: 0,
              focus: states.contains(WidgetState.focused) ? 1 : 0,
              focusColor: c.focus,
            ),
        child: area,
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<Axis>('axis', axis));
  }
}

/// Two panes with a line between them that can be dragged to change their
/// sizes. The arrow keys move it too.
///
/// ```dart
/// ClaySplitView(first: const Text('Habits'), second: const Text('Drink water'))
/// ```
class ClaySplitView extends StatelessWidget {
  /// [first] and [second] side by side, or one above the other.
  const ClaySplitView({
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

  /// The other pane.
  final Widget second;

  /// Whether they are side by side ([Axis.horizontal]) or one above the other.
  final Axis axis;

  /// The share of the space that the first pane has at first, from 0 to 1.
  final double initialFraction;

  /// The smallest width of the first pane, or its smallest height.
  final double minFirst;

  /// The smallest width of the second pane, or its smallest height.
  final double minSecond;

  /// Called with the new share of the first pane while the line moves.
  final ValueChanged<double>? onChanged;

  /// The name of the line for a screen reader; null uses a text in the user's
  /// language.
  final String? semanticLabel;

  /// The style; it overrides [ClayThemeData.splitViewStyle]. `backgroundColor`
  /// is for the handle on the line.
  ///
  /// Doesn't use `foregroundColor`, `textStyle` and `iconSize`.
  final ClayStyle? style;

  static const double _line = 2;
  static const double _reach = 16;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.splitViewStyle];
    // Nothing a tap reaches sits under the groove's reach.
    const clear = (_reach - _line) / 2;
    final across = axis == Axis.horizontal;
    // Each pane's padding: by default, clear of the handle's reach.
    final pad = RawStyleOf(
      layers,
      const {},
    ).padding(Directionality.of(context));
    return RawSplitView(
      first: Padding(
        padding:
            pad ??
            (across
                ? const EdgeInsetsDirectional.only(end: clear)
                : const EdgeInsets.only(bottom: clear)),
        child: first,
      ),
      second: Padding(
        padding:
            pad ??
            (across
                ? const EdgeInsetsDirectional.only(start: clear)
                : const EdgeInsets.only(top: clear)),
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
      dividerThickness: _line,
      hitExtent: _reach,
      dividerBuilder: (context, states, axis) {
        final along = axis == Axis.horizontal;
        final layered = RawStyleOf(layers, states);
        // The grip's size: 12 across the line and 44 along it.
        final grip = layered.sizeOf(Size(along ? 12 : 44, along ? 44 : 12));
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
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Color.lerp(c.well, c.track, 0.7),
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ),
            OverflowBox(
              maxWidth: grip.width,
              maxHeight: grip.height,
              child: AnimatedOpacity(
                opacity: shown ? 1 : 0,
                duration: const Duration(milliseconds: 120),
                child: SizedBox(
                  width: grip.width,
                  height: grip.height,
                  // The grip in the style's outline, line, depth and shadows.
                  child: AnimatedClaySurface(
                    decoration:
                        clayStyledDecoration(
                          ClaySurfaceDecoration.raised(
                            c,
                            color: layered.backgroundColor,
                            radius: clayHeldCorner(theme, 6),
                          ).copyWith(elevation: 0.6),
                          theme,
                          layered,
                          RawCorner.extraSmall,
                        ).copyWith(
                          press: held ? 1 : 0,
                          focus: states.contains(WidgetState.focused) ? 1 : 0,
                          focusColor: c.focus,
                        ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Axis>('axis', axis))
      ..add(DoubleProperty('initialFraction', initialFraction));
  }
}

/// Slides shown one at a time, with buttons for the previous and the next one
/// and a dot for each. A swipe or the arrow keys move it too.
///
/// A shadow round a slide is cut off, so use pictures or flat surfaces.
///
/// ```dart
/// ClayCarousel(itemCount: 3, itemBuilder: (context, i) => Center(child: Text('Tip ${i + 1}')))
/// ```
class ClayCarousel extends StatelessWidget {
  /// A carousel of [itemCount] slides.
  const ClayCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.aspectRatio = 16 / 9,
    this.semanticLabel,
    this.controller,
    this.onPageChanged,
    this.style,
  });

  /// How many slides.
  final int itemCount;

  /// Builds a slide.
  final IndexedWidgetBuilder itemBuilder;

  /// The width of a slide divided by its height.
  final double aspectRatio;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Moves the carousel from outside, as a [PageController] does with a
  /// [PageView], and tells which slide is shown. You create it and dispose it.
  ///
  /// ```dart
  /// ClayCarousel(
  ///   controller: pager,
  ///   itemCount: 3,
  ///   itemBuilder: (context, index) => Text('Photo $index'),
  /// )
  /// ```
  final RawCarouselController? controller;

  /// Called with the index of the slide that comes into view.
  final ValueChanged<int>? onPageChanged;

  /// The style; it overrides [ClayThemeData.carouselStyle]. It is for the frame
  /// round the slides.
  ///
  /// Doesn't use `foregroundColor`, `textStyle` and `iconSize`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final layered = RawStyleOf([style, theme.carouselStyle], const {});
    final radius = clayCornerRadius(theme, layered, RawCorner.large);
    final well = clayStyledDecoration(
      ClaySurfaceDecoration.well(
        c,
        color: layered.backgroundColor,
        radius: radius,
      ),
      theme,
      layered,
      RawCorner.large,
    );
    // The slides cut to the well's corners less its padding (family rule 8).
    final pad =
        layered.padding(Directionality.of(context)) ??
        const EdgeInsets.all(ClaySpacing.tight);
    final inner = clayNestedIn(well, well, pad);
    return RawCarousel(
      itemCount: itemCount,
      itemBuilder: itemBuilder,
      semanticLabel: semanticLabel,
      onPageChanged: onPageChanged,
      controller: controller,
      layoutBuilder: (context, viewport, controls) => layered.constrain(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: aspectRatio,
              child: AnimatedClaySurface(
                decoration: well.copyWith(
                  focus: controls.focused ? 1 : 0,
                  focusColor: c.focus,
                ),
                child: Padding(
                  padding: pad,
                  child: ClayCornerClip(
                    radius: inner.radius,
                    shape: inner.shape,
                    child: viewport,
                  ),
                ),
              ),
            ),
            const SizedBox(height: ClaySpacing.medium),
            Row(
              children: [
                ClayIconButton(
                  onPressed: controls.previous,
                  tooltip: words.previousPageTooltip,
                  icon: clayGlyph(context, RawGlyph.chevronStart),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      // Each dot a key at the platform's tap size where the
                      // row holds them all; else the dots show the page only,
                      // and the arrows, a swipe and the keys turn it.
                      final reach = RawTapTargets.of(context).sizeOn().width;
                      final pad =
                          RawStyleOf(
                            [theme.pageDotsStyle],
                            const {},
                          ).padding(Directionality.of(context))?.horizontal ??
                          ClaySpacing.tight * 2;
                      // The shown page's pill is 22 wide, another's dot 8,
                      // each with one even gap: the dots' padding, or as
                      // much as brings an 8 dot to the tap size.
                      final gap = math.max(pad, reach - 8);
                      final needed =
                          (controls.count - 1) * (8 + gap) + 22 + gap;
                      final keys = needed <= box.maxWidth;
                      final dots = ClayPageDots(
                        pageCount: controls.count,
                        page: controls.page,
                        onPageChanged: keys ? controls.goToPage : null,
                      );
                      return Center(
                        child: keys
                            ? dots
                            : FittedBox(fit: BoxFit.scaleDown, child: dots),
                      );
                    },
                  ),
                ),
                ClayIconButton(
                  onPressed: controls.next,
                  tooltip: words.nextPageTooltip,
                  icon: clayGlyph(context, RawGlyph.chevronEnd),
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

/// A list whose rows can be moved, each with a handle at its start. The arrow
/// keys move a row too.
///
/// ```dart
/// ClayReorderableList<String>(items: const ['Walk', 'Read'], onReorder: (from, to) {}, labelOf: (s) => s, itemBuilder: (context, s) => Text(s))
/// ```
class ClayReorderableList<T extends Object> extends StatelessWidget {
  /// A list of [items].
  const ClayReorderableList({
    super.key,
    required this.items,
    required this.onReorder,
    required this.itemBuilder,
    required this.labelOf,
    this.shrinkWrap = true,
    this.style,
  });

  /// The values of the rows.
  final List<T> items;

  /// Called to move the item at `from` to before the item at `to`.
  final void Function(int from, int to) onReorder;

  /// Builds the content of a row.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// The name of a row for a screen reader.
  final String Function(T item) labelOf;

  /// Whether the list is only as high as its rows.
  final bool shrinkWrap;

  /// The style; it overrides [ClayThemeData.reorderableListStyle].
  ///
  /// Doesn't use `padding`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final rowHeight = theme.controlHeight + 8;
    final layered = RawStyleOf([style, theme.reorderableListStyle], const {});
    final radius = clayCornerRadius(theme, layered, RawCorner.large);
    return layered.constrain(
      ClaySurface(
        decoration: clayStyledDecoration(
          ClaySurfaceDecoration.raised(
            c,
            color: layered.backgroundColor,
            radius: radius,
          ),
          theme,
          layered,
          RawCorner.large,
        ),
        child: ClayCornerClip(
          radius: radius,
          shape: clayCornerShape(theme, layered, RawCorner.large),
          child: RawReorderableList<T>(
            items: items,
            onReorder: onReorder,
            labelOf: labelOf,
            shrinkWrap: shrinkWrap,
            // The row a drag holds lifts off the card as a slab of its own.
            proxyDecorator: (child, index, animation) => AnimatedBuilder(
              animation: animation,
              builder: (context, _) => Transform.scale(
                scale: 1 + 0.02 * animation.value,
                child: ClaySurface(
                  decoration: ClaySurfaceDecoration.floating(
                    c,
                    color: layered.backgroundColor,
                    radius: theme.shapeScheme.corners.medium,
                  ),
                  child: _LiftedRow(child: child),
                ),
              ),
            ),
            itemBuilder: (context, item, reorder) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (reorder.index > 0)
                  const _RowLine(
                    child: ClayGroove(indent: 48, endIndent: ClaySpacing.roomy),
                  ),
                DefaultTextStyle.merge(
                  style: theme.textTheme.body
                      .merge(layered.textStyle)
                      .copyWith(color: layered.foregroundColor ?? c.text),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: rowHeight),
                    child: Row(
                      children: [
                        // The grip is the row's second Tab stop: held by the
                        // keyboard a small well opens under it in the focus
                        // colour's rim, as under a bare glyph key.
                        reorder.buildHandle((context, states, _) {
                          final focused = states.contains(WidgetState.focused);
                          return MouseRegion(
                            cursor: SystemMouseCursors.grab,
                            child: SizedBox(
                              width: 48,
                              height: rowHeight,
                              child: Center(
                                child: SizedBox.square(
                                  dimension: 36,
                                  child: AnimatedClaySurface(
                                    decoration:
                                        ClaySurfaceDecoration.well(
                                          c,
                                          radius: clayRoundEnd(theme, 18),
                                        ).copyWith(
                                          lightOpacity: focused ? null : 0,
                                          shadeOpacity: focused ? null : 0,
                                          color: focused
                                              ? null
                                              : c.well.withValues(alpha: 0),
                                          focus: focused ? 1 : 0,
                                        ),
                                    child: Center(
                                      child: clayGlyph(
                                        context,
                                        RawGlyph.dragHandle,
                                        size: layered.iconSize ?? 20,
                                        color: focused
                                            ? c.text
                                            : c.textSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                        Expanded(child: itemBuilder(context, item)),
                        const SizedBox(width: ClaySpacing.regular),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('items', items.length));
  }
}

// The row that is lifted out of a [ClayReorderableList].
class _LiftedRow extends InheritedWidget {
  const _LiftedRow({required super.child});

  @override
  bool updateShouldNotify(_LiftedRow oldWidget) => false;
}

// The line above a row of a [ClayReorderableList]. It stays in the list as the row is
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

/// An action behind a [ClaySwipeRow].
@immutable
class ClaySwipeAction {
  /// An action with [label] that calls [onPressed].
  const ClaySwipeAction({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
  });

  /// The label.
  final Widget label;

  /// Called when it is pressed.
  final VoidCallback onPressed;

  /// An icon above the label.
  final Widget? icon;

  /// Whether it destroys something. It is then red.
  final bool isDestructiveAction;
}

/// A row with actions behind it, which a swipe shows. A long swipe runs the
/// action at the edge. A screen reader has them as actions of the row.
///
/// ```dart
/// ClaySwipeRow(endActions: [ClaySwipeAction(label: const Text('Delete'), onPressed: () {}, isDestructiveAction: true)], child: const Text('Drink water'))
/// ```
class ClaySwipeRow extends StatelessWidget {
  /// [child] with actions behind it.
  const ClaySwipeRow({
    super.key,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
    this.style,
  });

  /// The row, such as a `ClayListTile`.
  final Widget child;

  /// The actions at the start, which a swipe toward the end shows.
  final List<ClaySwipeAction> startActions;

  /// The actions at the end, which a swipe toward the start shows.
  final List<ClaySwipeAction> endActions;

  /// The style; it overrides [ClayThemeData.swipeRowStyle]. It is for the
  /// actions; one that destroys something keeps its red.
  ///
  /// Doesn't use `minimumSize`, `maximumSize` and `fixedSize`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.swipeRowStyle], const {});
    RawSwipeAction wrap(ClaySwipeAction a) => RawSwipeAction(
      label: clayTextOf(a.label) ?? '',
      labelWidget: a.label,
      onPressed: a.onPressed,
      isDestructiveAction: a.isDestructiveAction,
      data: a,
    );
    return RawSwipeActions(
      motion: RawMotion.spring(
        dampingRatio: ClayTheme.of(context).motion.panelSpring.dampingRatio,
        stiffness: ClayTheme.of(context).motion.panelSpring.stiffness,
      ),
      startActions: [for (final a in startActions) wrap(a)],
      endActions: [for (final a in endActions) wrap(a)],
      actionExtent: 88,
      actionBuilder: (context, action, details) {
        final a = action.data! as ClaySwipeAction;
        final pressed = details.states.contains(WidgetState.pressed);
        final fill = a.isDestructiveAction
            ? c.danger
            : layered.backgroundColor ?? c.accent;
        final ink = a.isDestructiveAction
            ? c.onColor(fill)
            : layered.foregroundColor ?? c.onColor(fill);
        // A plate of clay level with the row, so it casts nothing for the
        // row's edges to cut; a press dents it. On a group's slab its
        // corners keep concentric with the slab's, as a row's plate does.
        final slab = claySlabFor(context, ClaySwipeRow);
        final pad =
            layered.padding(Directionality.of(context)) ??
            const EdgeInsets.all(ClaySpacing.tight);
        final plate = ClaySurfaceDecoration.raised(
          c,
          color: fill,
          radius: theme.shapeScheme.corners.medium,
        ).copyWith(elevation: 0);
        // The plate in the style's outline, line, depth and shadows; on a
        // slab, its corners less the padding (family rule 8).
        final nested = slab == null
            ? plate
            : clayNestedIn(
                plate,
                ClaySurfaceDecoration.raised(
                  c,
                  radius: slab.radius,
                ).copyWith(shape: slab.shape),
                pad,
              );
        return Padding(
          padding: pad,
          child: AnimatedClaySurface(
            decoration:
                clayStyledDecoration(
                  nested,
                  theme,
                  layered,
                  RawCorner.medium,
                ).copyWith(
                  press: pressed ? 1 : 0,
                  focus: details.states.contains(WidgetState.focused) ? 1 : 0,
                  focusColor: c.focus,
                ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (a.icon case final glyph?)
                    ClayGlyphSlot(
                      glyph,
                      size: layered.iconSize ?? 20,
                      color: ink,
                    ),
                  claySlot(
                    a.label,
                    theme.textTheme.caption
                        .copyWith(
                          fontWeight: FontWeight.w600,
                          fontVariations: clayWeight(FontWeight.w600),
                        )
                        .merge(layered.textStyle)
                        .copyWith(color: ink),
                    (w, s) => Text(w, maxLines: 1, style: s),
                    maxLines: 1,
                  ),
                ],
              ),
            ),
          ),
        );
      },
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('startActions', startActions.length))
      ..add(IntProperty('endActions', endActions.length));
  }
}

/// Refreshes a list when it is pulled down. A circle shows how far it is
/// pulled, turns while [onRefresh] runs and ends with a check mark.
///
/// ```dart
/// ClayPullToRefresh(onRefresh: () async {}, child: ListView(children: const [Text('Today')]))
/// ```
class ClayPullToRefresh extends StatelessWidget {
  /// [child], refreshed by [onRefresh].
  const ClayPullToRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
    this.style,
  });

  /// Refreshes the list. The circle turns until it completes.
  final Future<void> Function() onRefresh;

  /// The scrolling list.
  final Widget child;

  /// The style; it overrides [ClayThemeData.pullToRefreshStyle].
  /// `backgroundColor` is for the circle when it is pulled far enough, and
  /// `foregroundColor` for its icon.
  ///
  /// Doesn't use `padding` and `textStyle`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.pullToRefreshStyle], const {});
    final warm = layered.backgroundColor ?? c.accent;
    final side = layered.squareOf(40);
    return RawRefreshIndicator(
      onRefresh: onRefresh,
      indicatorBuilder: (context, details) {
        final armed = details.mode == RawRefreshIndicatorMode.armed;
        final done = details.mode == RawRefreshIndicatorMode.done;
        final turning = details.mode == RawRefreshIndicatorMode.refresh;
        final coral = armed || done;
        final ink = coral
            ? layered.foregroundColor ?? c.onColor(warm)
            : c.textSecondary;
        return SizedBox(
          height: details.extent,
          child: ClipRect(
            // It grows with the pull, whole: in less than its height it would be
            // pressed flat.
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.all(ClaySpacing.small),
                  child: SizedBox.square(
                    dimension: side,
                    // The ball in the style's outline, line, depth and shadows.
                    child: AnimatedClaySurface(
                      decoration: clayStyledDecoration(
                        ClaySurfaceDecoration.raised(
                          c,
                          color: coral ? warm : null,
                          radius: side / 2,
                        ).copyWith(elevation: 0.7),
                        theme,
                        layered,
                        RawCorner.full,
                        alwaysRound: true,
                      ),
                      child: Center(
                        child: turning
                            ? const ClaySpinner(size: 24)
                            : Transform.rotate(
                                angle: done
                                    ? 0
                                    : math.pi *
                                          details.progress.clamp(0.0, 1.0),
                                child: clayGlyph(
                                  context,
                                  done ? RawGlyph.check : ClayGlyph.pull,
                                  size: layered.iconSize ?? 20,
                                  color: ink,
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

/// The nodes of a [ClayTree], and which are open and selected. You create it
/// and dispose it.
class ClayTreeController<T extends Object> extends RawTreeController<T> {
  /// A controller for the nodes in [roots]; [childrenOf] returns the nodes
  /// inside a node.
  ClayTreeController({
    required super.roots,
    required super.childrenOf,
    super.expanded,
  });
}

/// A tree: rows that open to show the rows inside them. The arrow keys move
/// through it and open and close the rows, and Enter calls [onActivate].
///
/// ```dart
/// ClayTree<String>(controller: controller, labelOf: (node) => node)
/// ```
class ClayTree<T extends Object> extends StatelessWidget {
  /// A tree over [controller].
  const ClayTree({
    super.key,
    required this.controller,
    required this.labelOf,
    this.itemBuilder,
    this.iconOf,
    this.onActivate,
    this.semanticLabel,
    this.style,
  });

  /// The nodes, and which are open and selected.
  final ClayTreeController<T> controller;

  /// A node's text.
  final String Function(T node) labelOf;

  /// Builds the content of a row, in place of the text from [labelOf]. A screen
  /// reader still reads that text.
  final Widget Function(BuildContext context, T node)? itemBuilder;

  /// Returns the icon of a node; null for none.
  final Widget? Function(T node)? iconOf;

  /// Called with a node on Enter, or on a press on a node with nothing inside.
  final ValueChanged<T>? onActivate;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style; it overrides [ClayThemeData.treeStyle]. `backgroundColor` is
  /// for the chosen row.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.treeStyle];
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final still = rawReduceMotionOf(context);
    return RawTree<T>(
      controller: controller,
      labelOf: labelOf,
      onActivate: onActivate,
      semanticLabel: semanticLabel,
      rowBuilder: (context, item) {
        final states = item.states;
        final layered = RawStyleOf(layers, {
          ...states,
          if (item.selected) WidgetState.selected,
        });
        final ink = layered.foregroundColor ?? c.text;
        final icon = iconOf?.call(item.row.node);
        // Every row a top row's height (taller at a large text size), its
        // highlight the row's whole height at any depth: the indent moves
        // where it starts, never its size.
        return ConstrainedBox(
          constraints: layered.boxOf(
            BoxConstraints(minHeight: theme.controlHeight - 4),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var d = 0; d < item.row.depth; d++)
                  SizedBox(
                    width: 22,
                    child: Center(
                      child: SizedBox(
                        width: 2,
                        height: double.infinity,
                        child: ColoredBox(
                          color: Color.lerp(c.well, c.track, 0.5)!,
                        ),
                      ),
                    ),
                  ),
                // The row in the style's outline, line, depth and shadows.
                Expanded(
                  child: AnimatedClaySurface(
                    decoration: clayStyledDecoration(
                      _rowFace(
                        c,
                        states,
                        chosen: item.selected,
                        radius: clayCornerBetween(theme, 12),
                        fill: item.selected ? layered.backgroundColor : null,
                      ),
                      theme,
                      layered,
                      RawCorner.medium,
                    ),
                    child: Padding(
                      padding:
                          layered.padding(Directionality.of(context)) ??
                          const EdgeInsets.symmetric(
                            vertical: ClaySpacing.tight,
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
                                              : const Duration(
                                                  milliseconds: 180,
                                                ),
                                          curve: Curves.easeOutCubic,
                                          child: SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CustomPaint(
                                              painter: ClayChevronPainter(
                                                c.textSecondary,
                                                0,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                : null,
                          ),
                          if (icon != null) ...[
                            ClayGlyphSlot(
                              icon,
                              size: layered.iconSize ?? 18,
                              color: ink,
                            ),
                            const SizedBox(width: ClaySpacing.small),
                          ],
                          Expanded(
                            child: claySlot(
                              itemBuilder?.call(context, item.row.node) ??
                                  Text(labelOf(item.row.node)),
                              theme.textTheme.body
                                  .copyWith(
                                    color: ink,
                                    fontWeight: item.selected
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                    fontVariations: clayWeight(
                                      item.selected
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                    ),
                                  )
                                  .merge(layered.textStyle),
                              (w, s) => Text(
                                w,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: s,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: ClaySpacing.small),
                        ],
                      ),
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
