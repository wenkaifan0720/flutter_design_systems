/// Clay's collections: a data table on a clay card, a scroll area with a
/// clay thumb in a groove, a split view, a carousel in a well, a list
/// reordered by hand, a row with actions under it, pull to refresh and a
/// tree.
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
import 'shared/words_fit.dart';
import 'lists.dart' show ClayGroove;
import 'surface.dart';
import 'theme.dart';
import 'wayfinding.dart' show ClayPageDots, ClayPagination;
import 'shared/glyph_slot.dart';
import 'shared/slot.dart';
import 'shared/mound.dart';

/// A row's surface in a clay list: bare clay; a pale coral dent when chosen;
/// a low mound under the pointer or the keys, sunk under a press; under the
/// keys its rim catches the focus glow.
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

/// A column of a [ClayDataTable]: its share of the width in [flex].
class ClayDataColumn<R> extends RawDataColumn<R> {
  /// A column [id] headed [label].
  const ClayDataColumn({
    required super.id,
    required super.label,
    super.sortKey,
    super.numeric,
    this.flex = 1,
  });

  /// Its share of the table's width.
  final int flex;
}

/// The rows, sort, filter, page and selection of a [ClayDataTable]; the
/// caller makes it and disposes it.
class ClayTableController<R> extends RawDataTableController<R> {
  /// A controller over [rows] in [columns].
  ClayTableController({
    required super.rows,
    required List<ClayDataColumn<R>> super.columns,
    super.rowKey,
    super.pageSize,
    super.filter,
  });
}

/// A data table on a clay card: headings that sort on a tap (the sorted one
/// with its arrow), rows between soft grooves that come up under the pointer
/// and turn pale coral when chosen, and pages under it when there are many.
///
/// ```dart
/// ClayDataTable<({String name, int days})>(controller: controller, cell: (habit, column) => column == 'name' ? habit.name : '${habit.days} days')
/// ```
class ClayDataTable<R> extends StatelessWidget {
  /// A table over [controller]'s rows.
  const ClayDataTable({
    super.key,
    required this.controller,
    required this.cell,
    this.cellBuilder,
    this.selectable = true,
    this.onActivate,
    this.emptyText,
    this.style,
  });

  /// The rows and their state.
  final ClayTableController<R> controller;

  /// A cell's words: the row and the column's id.
  final String Function(R row, String columnId) cell;

  /// A cell as a widget, over [cell]'s words: a tag, a glyph, a figure in a
  /// surface of its own. It sits in the cell's padding, in the row's words and
  /// text colour (a [Text] in it takes them), at the column's end when the column is
  /// numeric. [cell] still gives the text a screen reader and the type-ahead
  /// read.
  final Widget Function(BuildContext context, R row, String columnId)?
  cellBuilder;

  /// Whether rows can be chosen.
  final bool selectable;

  /// A row opened (Enter, or a double tap).
  final ValueChanged<R>? onActivate;

  /// What it says when no row matches.
  final String? emptyText;

  /// This table's own style, over [ClayThemeData.dataTableStyle]: `fill`
  /// the card, a chosen row's dent under `selected`.
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `iconSize`,
  /// `depth` and `shadows`.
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
    final table = RawDataTable<R>(
      controller: controller,
      selectable: selectable,
      onActivate: onActivate,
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
                      width: _box,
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
                          return table;
                        }
                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: SizedBox(width: least, child: table),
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
    return least + (selectable ? _box : 0) + 2 * ClaySpacing.tight;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('selectable', value: selectable, ifTrue: 'selectable'),
    );
  }
}

/// A scroll area: its own scroll bar, a white clay pill riding a soft
/// groove, shown while it scrolls or the pointer is near; it takes the keys
/// (arrows, Page Up and Down) once focused, glowing then.
///
/// ```dart
/// ClayScrollArea(controller: controller, child: ListView(controller: controller, children: const [Text('Notes')]))
/// ```
class ClayScrollArea extends StatelessWidget {
  /// A scroll area over [child], driven by [controller].
  const ClayScrollArea({
    super.key,
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.semanticLabel,
    this.style,
  });

  /// The scroll it follows; [child]'s scroll view must take it too.
  final ScrollController controller;

  /// The scrolling content.
  final Widget child;

  /// Which way it scrolls.
  final Axis axis;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// This area's own style, over [ClayThemeData.scrollAreaStyle]: `fill`
  /// the thumb.
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `depth` and `shadows`.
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

/// Two panes and a groove between them that a drag, or the arrows once
/// focused, moves; a small clay grip rises on the groove under the pointer,
/// the keys or a finger.
///
/// ```dart
/// ClaySplitView(first: const Text('Habits'), second: const Text('Drink water'))
/// ```
class ClaySplitView extends StatelessWidget {
  /// [first] and [second] side by side (or one over the other).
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

  /// The start (or top) pane.
  final Widget first;

  /// The end (or bottom) pane.
  final Widget second;

  /// Which way the panes lie.
  final Axis axis;

  /// The first pane's share at first.
  final double initialFraction;

  /// The first pane's least extent.
  final double minFirst;

  /// The second pane's least extent.
  final double minSecond;

  /// The first pane's share as it moves.
  final ValueChanged<double>? onChanged;

  /// What a screen reader calls the groove.
  final String? semanticLabel;

  /// This view's own style, over [ClayThemeData.splitViewStyle]: `fill` the
  /// grip.
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `depth` and `shadows`.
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
                            radius: 6,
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

/// A carousel: slides set in a well, turned by a swipe, the arrows beside
/// the dots under it, or the keys once focused. A slide lies in the well
/// (a picture, a tinted panel casting no shadow): the well's edge would
/// cut the shadow of anything that fills it.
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

  /// The well's shape.
  final double aspectRatio;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Drives the carousel from outside, as a [PageController] drives a
  /// [PageView]: an app's own pager turns it ([RawCarouselController.nextPage],
  /// [RawCarouselController.animateToPage]) and reads the slide in view from
  /// [RawCarouselController.page], which a swipe moves too. The carousel starts
  /// on the controller's page. The caller disposes it, as a [PageController].
  /// ui_core's [RawCarouselController] shows a carousel with a pager of an
  /// app's own.
  ///
  /// ```dart
  /// ClayCarousel(
  ///   controller: pager,
  ///   itemCount: 3,
  ///   itemBuilder: (context, index) => Text('Photo $index'),
  /// )
  /// ```
  final RawCarouselController? controller;

  /// A slide turned to.
  final ValueChanged<int>? onPageChanged;

  /// This carousel's own style, over [ClayThemeData.carouselStyle]: `fill`
  /// the well its slides sit in, `shape` its corners.
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `depth` and `shadows`.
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

/// A list put in order by hand: rows on a clay card, each with a grip at
/// its start; a drag lifts a row off the card and sets it down elsewhere,
/// and the keys move it up or down (said as it moves).
///
/// ```dart
/// ClayReorderableList<String>(items: const ['Walk', 'Read'], onReorder: (from, to) {}, labelOf: (s) => s, itemBuilder: (context, s) => Text(s))
/// ```
class ClayReorderableList<T extends Object> extends StatelessWidget {
  /// A list of [items] put in order by hand.
  const ClayReorderableList({
    super.key,
    required this.items,
    required this.onReorder,
    required this.itemBuilder,
    required this.labelOf,
    this.shrinkWrap = true,
    this.style,
  });

  /// The rows, in order.
  final List<T> items;

  /// A row moved: its index `from`, and the index it now stands before,
  /// `to`.
  final void Function(int from, int to) onReorder;

  /// A row's content, after its grip.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// What a screen reader calls a row.
  final String Function(T item) labelOf;

  /// Whether it sizes to its rows (inside another scroll).
  final bool shrinkWrap;

  /// This list's own style, over [ClayThemeData.reorderableListStyle]:
  /// `fill` the slab, `foreground` the text, `shape` its corners.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `iconSize`, `depth` and `shadows`.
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
                  child: child,
                ),
              ),
            ),
            itemBuilder: (context, item, reorder) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (reorder.index > 0)
                  const ClayGroove(indent: 48, endIndent: ClaySpacing.roomy),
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
                                          radius: 18,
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

/// One action under a [ClaySwipeRow].
@immutable
class ClaySwipeAction {
  /// An action named [label] that does [onPressed].
  const ClaySwipeAction({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
  });

  /// Its text.
  final Widget label;

  /// What it does.
  final VoidCallback onPressed;

  /// Its glyph, over the text: an [Icon] or any widget, drawn at the
  /// action's icon size in its text colour.
  final Widget? icon;

  /// Whether it destroys something: a danger slab.
  final bool isDestructiveAction;
}

/// A row with actions under it: a swipe slides the row aside and shows
/// them as plates of clay level with the row (coral, or the danger red); a
/// long swipe takes the last; a scroll of the list closes it. Its rows go in
/// a [ClayGroup] as any row does: the group's slab clips them at its round
/// outline, and the plates keep concentric with its corners.
///
/// ```dart
/// ClaySwipeRow(endActions: [ClaySwipeAction(label: const Text('Delete'), onPressed: () {}, isDestructiveAction: true)], child: const Text('Drink water'))
/// ```
class ClaySwipeRow extends StatelessWidget {
  /// [child] with [startActions] and [endActions] under it.
  const ClaySwipeRow({
    super.key,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
    this.style,
  });

  /// The row.
  final Widget child;

  /// The actions a swipe toward the end shows.
  final List<ClaySwipeAction> startActions;

  /// The actions a swipe toward the start shows.
  final List<ClaySwipeAction> endActions;

  /// This row's own style, over [ClayThemeData.swipeRowStyle]: `fill` the
  /// clay of an action that is not destructive, `foreground` its text colour.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `textStyle`, `iconSize`, `depth` and `shadows`.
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

/// Pull to refresh: pulled past its mark a clay ball turns its arrow; let
/// go, it spins until [onRefresh] ends, then shows a coral check.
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

  /// Fetches again.
  final Future<void> Function() onRefresh;

  /// The scrolling content.
  final Widget child;

  /// Its own style, over [ClayThemeData.pullToRefreshStyle]: `fill` the
  /// ball once a release would refresh, `foreground` its glyph.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize`, `iconSize`, `depth`
  /// and `shadows`.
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
            child: Center(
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
                  ),
                  child: Center(
                    child: turning
                        ? const ClaySpinner(size: 24)
                        : Transform.rotate(
                            angle: done
                                ? 0
                                : math.pi * details.progress.clamp(0.0, 1.0),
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
        );
      },
      child: child,
    );
  }
}

/// The nodes of a [ClayTree], which open, and which is chosen; the caller
/// makes it and disposes it.
class ClayTreeController<T extends Object> extends RawTreeController<T> {
  /// A controller over [roots], each node's children by [childrenOf].
  ClayTreeController({
    required super.roots,
    required super.childrenOf,
    super.expanded,
  });
}

/// A tree: nested rows with soft grooves down their depth, a chevron that
/// opens a node, the chosen row a pale coral dent. The arrows walk it, Right
/// and Left open and close a node.
///
/// ```dart
/// ClayTree<String>(controller: controller, labelOf: (node) => node)
/// ```
class ClayTree<T extends Object> extends StatelessWidget {
  /// A tree over [controller]'s nodes.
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

  /// The nodes and their state.
  final ClayTreeController<T> controller;

  /// A node's words.
  final String Function(T node) labelOf;

  /// A node's row content as a widget, over [labelOf]'s words: a name with a
  /// count, a tag after it. It stands in the row's words and text colour (a [Text]
  /// in it takes them); [labelOf] still gives the text a screen reader and
  /// the type-ahead read.
  final Widget Function(BuildContext context, T node)? itemBuilder;

  /// A node's glyph: an [Icon] or any widget, drawn at the row's icon size
  /// in its text colour; null, none.
  final Widget? Function(T node)? iconOf;

  /// A node opened (Enter, or a tap on a leaf).
  final ValueChanged<T>? onActivate;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// This tree's own style, over [ClayThemeData.treeStyle]: `fill` the
  /// chosen row's dent.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.treeStyle];
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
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
