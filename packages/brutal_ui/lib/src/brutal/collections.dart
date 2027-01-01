/// [BrutalDataTable], [BrutalScrollArea], [BrutalSplitView], [BrutalCarousel],
/// [BrutalReorderableList], [BrutalSwipeRow], [BrutalPullToRefresh] and
/// [BrutalTree].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'feedback.dart';
import 'lists.dart';
import 'localizations.dart';
import 'shared/glyph_slot.dart';
import 'shared/pointer_rule.dart';
import 'shared/row_inset.dart';
import 'surface.dart';
import 'theme.dart';
import 'wayfinding.dart';
import 'shared/slot.dart';

/// A column of a [BrutalDataTable]. The user can sort by it when it has a
/// [sortKey].
class BrutalDataColumn<R> extends RawDataColumn<R> {
  /// A column with this [id] and the heading [label].
  const BrutalDataColumn({
    required super.id,
    required super.label,
    super.sortKey,
    super.numeric,
    this.flex = 1,
  });

  /// Its share of the width of the table.
  final int flex;
}

/// The rows of a [BrutalDataTable], with the filter ([query]), the sorting, the
/// selection and the page.
///
/// Make it in a State and dispose it.
///
/// ```dart
/// final table = BrutalTableController<Map<String, String>>(rows: orders, columns: [BrutalDataColumn(id: 'name', label: 'Name', sortKey: (o) => o['name']!)], pageSize: 10);
/// ```
class BrutalTableController<R> extends RawDataTableController<R> {
  /// A table of [rows] with [columns]. With [pageSize] null all rows are shown.
  BrutalTableController({
    required super.rows,
    required List<BrutalDataColumn<R>> super.columns,
    super.rowKey,
    super.pageSize,
    super.filter,
  });
}

/// A table that can sort, select and show its rows in pages.
///
/// A tap on a heading sorts by that column. A selected row has the colour
/// [BrutalColors.lead]. With [detailBuilder] a row can open and show more below
/// it.
///
/// The up and down arrows go from row to row, Space selects one, Shift selects
/// several, Ctrl or Cmd A selects the page, and Enter opens one with
/// [onActivate].
///
/// ```dart
/// BrutalDataTable<Map<String, String>>(controller: table, cell: (o, column) => o[column] ?? '')
/// ```
class BrutalDataTable<R> extends StatelessWidget {
  /// A table with the rows of [controller].
  const BrutalDataTable({
    super.key,
    required this.controller,
    required this.cell,
    this.cellBuilder,
    this.detailBuilder,
    this.selectable = true,
    this.onActivate,
    this.emptyText,
    this.style,
  });

  /// The rows, the columns and what is shown of them.
  final BrutalTableController<R> controller;

  /// The text of a cell, for a row and the id of a column.
  final String Function(R row, String columnId) cell;

  /// Builds the content of a cell, instead of the text of [cell]. A [Text] in
  /// it has the style of the row. A screen reader still uses [cell] for the
  /// name of the row.
  final Widget Function(BuildContext context, R row, String columnId)?
  cellBuilder;

  /// Builds what a row shows when it is open; null for a row that can't open.
  ///
  /// A plus at the start of the row or the right arrow key opens it, over the
  /// whole width of the table. It stays open when the user sorts or changes the
  /// page.
  final Widget? Function(BuildContext context, R row)? detailBuilder;

  /// Whether rows can be selected with a tap or Space.
  final bool selectable;

  /// Called for a row on Enter, or on a tap when rows can't be selected.
  final ValueChanged<R>? onActivate;

  /// The text when there are no rows; null uses "No results" in the user's
  /// language.
  final String? emptyText;

  /// Its style, over [BrutalThemeData.dataTableStyle].
  ///
  /// Uses `backgroundColor` and `foregroundColor` for a row in its state,
  /// `sideColor` for the border and the lines, `padding` and `textStyle` for
  /// the cells, and `iconSize` for the sort icon. The row with the headings
  /// keeps its colours, and so does a pressed row.
  final BrutalStyle? style;

  static const double _box = 48;
  static const double _opener = 40;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final opens = detailBuilder != null;
    final layers = [style, theme.dataTableStyle];
    final frame = RawStyleOf(layers, const {});
    final rule = frame.side?.color ?? frame.sideColor ?? theme.ruleColor;
    BrutalDataColumn<R> brutal(RawDataColumn<R> col) =>
        col as BrutalDataColumn<R>;
    Widget check(bool on, Color ink, {bool some = false}) => SizedBox(
      width: _box,
      child: Center(
        child: SizedBox.square(
          dimension: 18,
          child: DecoratedBox(
            decoration: brutalFrame(
              theme,
              ink,
              theme.borderWidth,
              fill: on ? ink : null,
            ),
            child: on
                ? brutalGlyph(
                    context,
                    RawGlyph.check,
                    size: frame.iconSize ?? 14,
                    color: c.onColor(ink),
                  )
                : some
                ? Center(
                    child: SizedBox(
                      width: 8,
                      height: 2,
                      child: ColoredBox(color: ink),
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
    final pad =
        frame.padding(Directionality.of(context)) ??
        const EdgeInsets.symmetric(
          horizontal: BrutalSpacing.medium,
          vertical: BrutalSpacing.medium,
        );
    // The plus a press opens the row by; a row with nothing inside keeps its
    // room. The row itself says whether it is open.
    Widget opener(RawDataRowDetails<R> row, Color ink) => SizedBox(
      width: _opener,
      child: switch (row.toggleExpanded) {
        null => null,
        final toggle => ExcludeSemantics(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: toggle,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: Center(
                child: _OpenMark(open: row.isExpanded, color: ink),
              ),
            ),
          ),
        ),
      },
    );
    Widget table(double? view) => RawDataTable<R>(
      controller: controller,
      selectable: selectable,
      onActivate: onActivate,
      detailBuilder: detailBuilder,
      viewportWidth: view,
      motion: theme.motion.move,
      // Under a rule, on the page's own colour, from the plus's rule on.
      detailRowBuilder: (context, row, detail, animation) => SizeTransition(
        sizeFactor: animation,
        alignment: Alignment.topCenter,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            BrutalRule(color: rule),
            ColoredBox(
              color: c.paper,
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: _opener + theme.borderWidth + BrutalSpacing.medium,
                  end: BrutalSpacing.regular,
                  top: BrutalSpacing.medium,
                  bottom: BrutalSpacing.regular,
                ),
                child: DefaultTextStyle.merge(
                  style: t.secondary.copyWith(color: c.foreground),
                  child: detail,
                ),
              ),
            ),
          ],
        ),
      ),
      headerBuilder: (context, column, sort, states) {
        final lit = states.contains(WidgetState.pressed);
        final words = Text(
          theme.letters(
            column.label,
            locale: Localizations.maybeLocaleOf(context),
          ),
          semanticsLabel: column.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: t.caption.copyWith(color: lit ? c.foreground : c.paper),
        );
        return ColoredBox(
          color: lit ? c.paper : c.foreground,
          child: BrutalCellMark(
            states,
            focus: c.paper,
            ink: lit ? c.foreground : c.paper,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: _box),
              child: Padding(
                padding: pad,
                child: Row(
                  mainAxisAlignment: column.numeric
                      ? MainAxisAlignment.end
                      : MainAxisAlignment.start,
                  children: [
                    Flexible(child: words),
                    if (column.sortable) ...[
                      const SizedBox(width: BrutalSpacing.tight),
                      brutalGlyph(
                        context,
                        switch (sort) {
                          RawSortDirection.ascending => RawGlyph.sortAscending,
                          RawSortDirection.descending =>
                            RawGlyph.sortDescending,
                          null => RawGlyph.sortable,
                        },
                        size: 14,
                        color: (lit ? c.foreground : c.paper).withValues(
                          alpha: sort == null ? 0.6 : 1,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
      headerRowBuilder: (context, cells) {
        final page = controller.pageSelection;
        return ColoredBox(
          color: c.foreground,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (opens) const SizedBox(width: _opener),
                if (selectable) ...[
                  if (opens) BrutalRule(color: c.paper, vertical: true),
                  RawButton(
                    onPressed: controller.pageRows.isEmpty
                        ? null
                        : controller.togglePage,
                    semanticLabel: BrutalLocalizations.of(context)
                        .selectPageLabel,
                    checked: page == RawDataTableSelection.all,
                    // Held down, its cell turns over, as the head's other
                    // cells do.
                    builder: (context, states, _) {
                      final lit = states.contains(WidgetState.pressed);
                      final ink = lit ? c.foreground : c.paper;
                      return ColoredBox(
                        color: lit ? c.paper : c.paper.withValues(alpha: 0),
                        child: BrutalCellMark(
                          states,
                          focus: ink,
                          ink: ink,
                          child: check(
                            page == RawDataTableSelection.all,
                            ink,
                            some: page == RawDataTableSelection.some,
                          ),
                        ),
                      );
                    },
                  ),
                ],
                for (final (i, cellWidget) in cells.indexed) ...[
                  if (i > 0 || selectable || opens)
                    BrutalRule(color: c.paper, vertical: true),
                  Expanded(
                    flex: brutal(controller.columns[i]).flex,
                    child: cellWidget,
                  ),
                ],
              ],
            ),
          ),
        );
      },
      // A cell's words take its row's ink (DefaultTextStyle), which follows
      // the row's fill: the lead block's black on a chosen row, the paper on
      // a pressed one; an ink the style gives wins.
      cellBuilder: (context, row, column) => Padding(
        padding: pad,
        child: Builder(
          builder: (context) {
            final words = frame
                .text(t.body)
                .copyWith(
                  color:
                      frame.textStyle?.color ??
                      DefaultTextStyle.of(context).style.color,
                );
            final own = cellBuilder?.call(context, row, column.id);
            if (own != null) {
              return DefaultTextStyle.merge(
                style: words,
                textAlign: column.numeric ? TextAlign.end : TextAlign.start,
                child: IconTheme.merge(
                  data: IconThemeData(color: words.color),
                  child: Align(
                    alignment: column.numeric
                        ? AlignmentDirectional.centerEnd
                        : AlignmentDirectional.centerStart,
                    child: own,
                  ),
                ),
              );
            }
            return Text(
              cell(row, column.id),
              textAlign: column.numeric ? TextAlign.end : TextAlign.start,
              style: column.numeric
                  ? words.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    )
                  : words,
            );
          },
        ),
      ),
      rowBuilder: (context, row, cells) {
        final pressed = row.states.contains(WidgetState.pressed);
        final layered = RawStyleOf(layers, {
          ...row.states,
          if (row.selected) WidgetState.selected,
        });
        final fill = pressed
            ? c.foreground
            : layered.backgroundColor ?? (row.selected ? c.lead : c.surface);
        final ink = pressed
            ? c.onColor(fill)
            : layered.foregroundColor ?? c.onColor(fill);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BrutalRule(color: rule),
            ColoredBox(
              color: fill,
              child: BrutalCellMark(
                row.states,
                focus: ink,
                ink: ink,
                child: DefaultTextStyle.merge(
                  style: TextStyle(color: ink),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (opens) opener(row, ink),
                        if (selectable) ...[
                          if (opens) BrutalRule(color: ink, vertical: true),
                          ExcludeSemantics(child: check(row.selected, ink)),
                        ],
                        for (final (i, cellWidget) in cells.indexed) ...[
                          if (i > 0 || selectable || opens)
                            BrutalRule(color: ink, vertical: true),
                          Expanded(
                            flex: brutal(controller.columns[i]).flex,
                            child: Align(
                              alignment: controller.columns[i].numeric
                                  ? AlignmentDirectional.centerEnd
                                  : AlignmentDirectional.centerStart,
                              widthFactor: 1,
                              child: cellWidget,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
    // Its sizes hold it.
    return frame.constrain(
      ListenableBuilder(
        listenable: controller,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            BrutalSurface(
              // The head and the first and last rows' fills take the frame's
              // corners.
              clipBehavior: Clip.antiAlias,
              decoration: frame.form(
                BrutalSurfaceDecoration(
                  fill: frame.backgroundColor ?? c.surface,
                  border: rule,
                  foreground: c.foreground,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Roomy(
                    least: opens
                        ? controller.columns.length *
                                  (MediaQuery.textScalerOf(context).scale(72) +
                                      pad.horizontal) +
                              _opener +
                              (selectable ? _box : 0)
                        : null,
                    builder: table,
                  ),
                  if (controller.pageRows.isEmpty) ...[
                    BrutalRule(color: rule),
                    Padding(
                      padding: const EdgeInsets.all(BrutalSpacing.regular),
                      child: Text(
                        emptyText ??
                            RawWidgetsLocalizations.of(context).noResultsLabel,
                        style: t.secondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (controller.pageSize != null && controller.pageCount > 1) ...[
              const SizedBox(height: BrutalSpacing.medium),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      selectable && controller.selectedCount > 0
                          ? RawWidgetsLocalizations.of(context)
                                .selectedRowCountTitle(controller.selectedCount)
                          : BrutalLocalizations.of(context)
                                .rowCount(controller.filteredRows.length),
                      style: t.secondary,
                    ),
                  ),
                  BrutalPagination(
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('selectable', value: selectable, ifTrue: 'selectable'))
      ..add(
        ObjectFlagProperty<Widget? Function(BuildContext context, R row)>.has(
          'detailBuilder',
          detailBuilder,
        ),
      );
  }
}

// A table whose rows open: where large text on a phone leaves a column no room
// for a word, it scrolls sideways, what is inside a row staying in view.
class _Roomy extends StatelessWidget {
  const _Roomy({required this.least, required this.builder});

  // The narrowest it is laid out; null: as wide as it is given.
  final double? least;
  final Widget Function(double? view) builder;

  @override
  Widget build(BuildContext context) {
    final least = this.least;
    if (least == null) return builder(null);
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth >= least
          ? builder(null)
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(width: least, child: builder(box.maxWidth)),
            ),
    );
  }
}

// What opens a row: a disclosure's plus, its upright gone while the row is open.
class _OpenMark extends StatelessWidget {
  const _OpenMark({required this.open, required this.color});

  final bool open;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 14,
    child: Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(width: 14, height: 2, child: ColoredBox(color: color)),
        if (!open)
          SizedBox(width: 2, height: 14, child: ColoredBox(color: color)),
      ],
    ),
  );
}

/// A scroll view with a square scrollbar, shown while it scrolls or while the
/// pointer is over it.
///
/// With the keyboard focus, the arrow keys and Page Up and Page Down scroll it.
///
/// ```dart
/// BrutalScrollArea(controller: scroll, child: ListView(controller: scroll, children: rows))
/// ```
class BrutalScrollArea extends StatelessWidget {
  /// A scrollbar for the scroll view with this [controller].
  const BrutalScrollArea({
    super.key,
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.semanticLabel,
    this.style,
  });

  /// The controller of the scroll view.
  final ScrollController controller;

  /// The scroll view.
  final Widget child;

  /// The direction in which it scrolls.
  final Axis axis;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [BrutalThemeData.scrollAreaStyle].
  ///
  /// Uses only `foregroundColor` for the scrollbar, and `sideColor` and `side`
  /// for the line of its track.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.scrollAreaStyle];
    final track = RawStyleOf(layers, const {});
    final rule = track.side?.color ?? track.sideColor;
    return RawScrollArea(
      controller: controller,
      axis: axis,
      semanticLabel: semanticLabel,
      thickness: 12,
      trackBuilder: (context, thumb) => AnimatedOpacity(
        opacity: thumb.visible ? 1 : 0,
        duration: const Duration(milliseconds: 120),
        child: Align(
          alignment: thumb.axis == Axis.vertical
              ? AlignmentDirectional.centerStart
              : AlignmentDirectional.topCenter,
          child: BrutalRule(vertical: thumb.axis == Axis.vertical, color: rule),
        ),
      ),
      thumbBuilder: (context, thumb) {
        final held = thumb.states.contains(WidgetState.pressed);
        return AnimatedOpacity(
          opacity: thumb.visible ? 1 : 0,
          duration: const Duration(milliseconds: 120),
          child: ColoredBox(
            color:
                RawStyleOf(layers, thumb.states).foregroundColor ??
                (held ? c.foreground : c.textMuted),
          ),
        );
      },
      frameBuilder: (context, states, area) => CustomPaint(
        foregroundPainter: states.contains(WidgetState.focused)
            ? BrutalInsetFocusPainter(c.foreground)
            : null,
        child: area,
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ScrollController>('controller', controller))
      ..add(DiagnosticsProperty<Axis>('axis', axis))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// Two areas beside each other, or one below the other, with a line between
/// them that can be dragged.
///
/// A small square on the line shows where. With the keyboard focus, the arrow
/// keys move it.
///
/// ```dart
/// BrutalSplitView(first: list, second: detail, initialFraction: 0.4)
/// ```
class BrutalSplitView extends StatelessWidget {
  /// Two areas, of which the first takes [initialFraction] at the start.
  const BrutalSplitView({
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

  /// The first area: at the start, or at the top.
  final Widget first;

  /// The second area.
  final Widget second;

  /// Whether the areas are beside each other or one below the other.
  final Axis axis;

  /// The share of the first area at the start, 0 to 1.
  final double initialFraction;

  /// The least size of the first area.
  final double minFirst;

  /// The least size of the second area.
  final double minSecond;

  /// Called with the share of the first area while it changes.
  final ValueChanged<double>? onChanged;

  /// The name of the line for a screen reader; null uses "Resize" in the user's
  /// language.
  final String? semanticLabel;

  /// Its style, over [BrutalThemeData.splitViewStyle].
  ///
  /// Uses only `backgroundColor` for the square, `sideColor`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize` and `fixedSize`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.splitViewStyle];
    return RawSplitView(
      first: first,
      second: second,
      axis: axis,
      initialFraction: initialFraction,
      minFirst: minFirst,
      minSecond: minSecond,
      onChanged: onChanged,
      semanticLabel: semanticLabel,
      dividerThickness: theme.borderWidth,
      hitExtent: 16,
      dividerBuilder: (context, states, axis) {
        final active =
            states.contains(WidgetState.pressed) ||
            states.contains(WidgetState.focused);
        final along = axis == Axis.horizontal;
        final layered = RawStyleOf(layers, states);
        final rule =
            layered.side?.color ?? layered.sideColor ?? theme.ruleColor;
        final grip = layered.sizeOf(
          along ? const Size(12, 32) : const Size(32, 12),
        );
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Positioned.fill(child: ColoredBox(color: rule)),
            // Its sizes and outline set the handle's.
            OverflowBox(
              maxWidth: grip.width,
              maxHeight: grip.height,
              child: SizedBox.fromSize(
                size: grip,
                child: DecoratedBox(
                  decoration: brutalFrame(
                    theme,
                    rule,
                    theme.borderWidth,
                    shape: layered.outlineIn(theme),
                    fill:
                        layered.backgroundColor ??
                        (active ? c.signal : c.surface),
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
      ..add(DiagnosticsProperty<Axis>('axis', axis))
      ..add(DoubleProperty('initialFraction', initialFraction))
      ..add(DoubleProperty('minFirst', minFirst))
      ..add(DoubleProperty('minSecond', minSecond))
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has('onChanged', onChanged),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// Pages in a frame, to swipe through or to turn with the arrow keys or two
/// buttons. Dots between the buttons show the current page.
///
/// ```dart
/// BrutalCarousel(itemCount: 3, itemBuilder: (context, i) => slides[i])
/// ```
class BrutalCarousel extends StatelessWidget {
  /// A carousel with [itemCount] pages.
  const BrutalCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.aspectRatio = 16 / 9,
    this.semanticLabel,
    this.controller,
    this.onPageChanged,
    this.style,
  });

  /// The number of pages.
  final int itemCount;

  /// Builds a page.
  final IndexedWidgetBuilder itemBuilder;

  /// The width of the frame divided by its height.
  final double aspectRatio;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Turns the carousel from outside and says which page is shown, as a
  /// [PageController] does for a [PageView]. Dispose it yourself.
  ///
  /// ```dart
  /// BrutalCarousel(
  ///   controller: pager,
  ///   itemCount: 3,
  ///   itemBuilder: (context, index) => Text('Photo $index'),
  /// )
  /// ```
  final RawCarouselController? controller;

  /// Called with the index of each new page.
  final ValueChanged<int>? onPageChanged;

  /// Its style, over [BrutalThemeData.carouselStyle].
  ///
  /// Uses `backgroundColor` and `sideColor` for the frame and the buttons, and
  /// `foregroundColor` and `iconSize` for the arrows. Also uses `mouseCursor`.
  /// Doesn't use `padding` and `textStyle`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.carouselStyle];
    final frame = RawStyleOf(layers, const {});
    final rule = frame.side?.color ?? frame.sideColor ?? theme.ruleColor;
    Widget turn(RawGlyph icon, String label, VoidCallback? onPressed) =>
        RawButton(
          mouseCursor: brutalCursor(layers),
          onPressed: onPressed,
          semanticLabel: label,
          builder: (context, states, _) {
            final disabled = onPressed == null;
            final lit = states.contains(WidgetState.pressed);
            final layered = RawStyleOf(layers, states);
            final ink = disabled
                ? c.textMuted
                : lit
                ? c.paper
                : layered.foregroundColor ?? c.foreground;
            return SizedBox.square(
              dimension: layered.squareOf(44),
              child: BrutalRuledSurface(
                states: states,
                decoration: layered.form(
                  BrutalSurfaceDecoration(
                    fill: lit
                        ? c.foreground
                        : layered.backgroundColor ?? c.surface,
                    border: disabled
                        ? c.disabled
                        : layered.side?.color ??
                              layered.sideColor ??
                              theme.ruleColor,
                    foreground: ink,
                    focus: states.contains(WidgetState.focused)
                        ? c.foreground
                        : c.foreground.withValues(alpha: 0),
                  ),
                ),
                child: brutalGlyph(
                  context,
                  icon,
                  size: layered.iconSize ?? 20,
                  color: ink,
                ),
              ),
            );
          },
        );
    return RawCarousel(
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
            child: BrutalSurface(
              clipBehavior: Clip.antiAlias,
              decoration: frame.form(
                BrutalSurfaceDecoration(
                  fill: frame.backgroundColor ?? c.surface,
                  border: rule,
                  foreground: c.foreground,
                  focus: controls.focused
                      ? c.foreground
                      : c.foreground.withValues(alpha: 0),
                ),
              ),
              child: ClipRect(child: viewport),
            ),
          ),
          const SizedBox(height: BrutalSpacing.medium),
          Row(
            children: [
              turn(
                BrutalGlyph.previous,
                RawWidgetsLocalizations.of(context).previousPageTooltip,
                controls.previous,
              ),
              Expanded(
                child: Center(
                  child: BrutalPageDots(
                    pageCount: controls.count,
                    page: controls.page,
                    onPageChanged: controls.goToPage,
                  ),
                ),
              ),
              turn(
                BrutalGlyph.next,
                RawWidgetsLocalizations.of(context).nextPageTooltip,
                controls.next,
              ),
            ],
          ),
        ],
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
      ..add(
        ObjectFlagProperty<IndexedWidgetBuilder>.has(
          'itemBuilder',
          itemBuilder,
        ),
      )
      ..add(DoubleProperty('aspectRatio', aspectRatio))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onPageChanged',
          onPageChanged,
        ),
      )
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A list whose rows the user can drag into another order, by the handle or
/// after a long press on the row.
///
/// With the keyboard, Alt with the up or down arrow moves the row whose handle
/// has the focus. A screen reader offers the same as actions.
///
/// ```dart
/// BrutalReorderableList<String>(items: acts, labelOf: (a) => a, onReorder: (from, to) => setState(() => acts.insert(to, acts.removeAt(from))), itemBuilder: (context, a) => Text(a))
/// ```
class BrutalReorderableList<T extends Object> extends StatelessWidget {
  /// A list of [items] whose order can change.
  const BrutalReorderableList({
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

  /// Called when a row was moved, with its old index and its new one, counted
  /// without the row itself.
  final void Function(int from, int to) onReorder;

  /// Builds the content of a row, beside its handle.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// The name of a row for a screen reader.
  final String Function(T item) labelOf;

  /// Whether the list is as high as its rows, as in a page that scrolls.
  final bool shrinkWrap;

  /// Its style, over [BrutalThemeData.reorderableListStyle].
  ///
  /// Uses `backgroundColor` for the list and the row that is dragged,
  /// `sideColor` for the border and the lines, `foregroundColor` and
  /// `textStyle` for the text, the height of `minimumSize` for the rows and
  /// `iconSize` for the handles. Doesn't use `padding`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.reorderableListStyle], const {});
    final fill = layered.backgroundColor ?? c.surface;
    final rule = layered.side?.color ?? layered.sideColor ?? theme.ruleColor;
    final words = layered.foregroundColor ?? c.foreground;
    final rowHeight = layered.minimumSize?.height ?? theme.controlHeight + 8;
    return BrutalSurface(
      clipBehavior: Clip.antiAlias,
      decoration: layered.form(
        BrutalSurfaceDecoration(fill: fill, border: rule, foreground: words),
      ),
      child: RawReorderableList<T>(
        items: items,
        onReorder: onReorder,
        labelOf: labelOf,
        shrinkWrap: shrinkWrap,
        proxyDecorator: (child, index, animation) => AnimatedBuilder(
          animation: animation,
          // Lifted against its shadow: up, and back from the end side.
          builder: (context, _) => Transform.translate(
            offset:
                -theme.shadowIn(Directionality.of(context)) * animation.value,
            child: BrutalSurface(
              decoration: layered.form(
                BrutalSurfaceDecoration(
                  fill: fill,
                  border: rule,
                  foreground: words,
                  shadow: theme.shadowColor,
                ),
              ),
              child: child,
            ),
          ),
        ),
        itemBuilder: (context, item, reorder) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (reorder.index > 0) BrutalRule(color: rule),
            DefaultTextStyle.merge(
              style: layered.text(theme.textTheme.body).copyWith(color: words),
              child: ConstrainedBox(
                constraints: layered.boxOf(
                  BoxConstraints(minHeight: rowHeight),
                ),
                child: Row(
                  children: [
                    // The grip is the row's second Tab stop: the keyboard's
                    // bar stands inside its lower edge, as in any cell.
                    reorder.buildHandle(
                      (context, states, _) => CustomPaint(
                        foregroundPainter: states.contains(WidgetState.focused)
                            ? BrutalInsetFocusPainter(c.foreground)
                            : null,
                        child: SizedBox(
                          width: 48,
                          height: rowHeight,
                          child: brutalGlyph(
                            context,
                            RawGlyph.dragHandle,
                            size: layered.iconSize ?? 20,
                            color: states.contains(WidgetState.focused)
                                ? c.foreground
                                : c.textMuted,
                          ),
                        ),
                      ),
                    ),
                    Expanded(child: itemBuilder(context, item)),
                    const SizedBox(width: BrutalSpacing.regular),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('items', items))
      ..add(
        ObjectFlagProperty<void Function(int from, int to)>.has(
          'onReorder',
          onReorder,
        ),
      )
      ..add(
        ObjectFlagProperty<Widget Function(BuildContext context, T item)>.has(
          'itemBuilder',
          itemBuilder,
        ),
      )
      ..add(ObjectFlagProperty<String Function(T item)>.has('labelOf', labelOf))
      ..add(FlagProperty('shrinkWrap', value: shrinkWrap, ifTrue: 'shrinkWrap'))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// An action of a [BrutalSwipeRow].
@immutable
class BrutalSwipeAction {
  /// An action with this [label].
  const BrutalSwipeAction({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
  });

  /// The label.
  final Widget label;

  /// Called on a tap. The row closes after it.
  final VoidCallback onPressed;

  /// An icon above the label.
  final Widget? icon;

  /// Whether the action destroys something. It then has the danger colour.
  final bool isDestructiveAction;
}

/// A row with actions behind its edges that a swipe shows. A long swipe calls
/// the first of them.
///
/// A screen reader offers them as actions of the row.
///
/// ```dart
/// BrutalSwipeRow(endActions: [BrutalSwipeAction(label: Text('Delete'), isDestructiveAction: true, onPressed: delete)], child: BrutalListTile(title: Text('Low Tide')))
/// ```
class BrutalSwipeRow extends StatelessWidget {
  /// A row with actions.
  const BrutalSwipeRow({
    super.key,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
    this.style,
  });

  /// The row.
  final Widget child;

  /// The actions at the start, shown by a swipe towards the end.
  final List<BrutalSwipeAction> startActions;

  /// The actions at the end, shown by a swipe towards the start.
  final List<BrutalSwipeAction> endActions;

  /// The style of the actions, over [BrutalThemeData.swipeRowStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`, `side`,
  /// `padding`, `textStyle` and `iconSize`. The colour of an action that
  /// destroys something stays. `shape`, `borderRadius` and `corners` don't
  /// change anything, because the row is square.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.swipeRowStyle];
    // In a list group the row runs on under the group's rule at each side:
    // its own row and the acts' words keep inside it.
    final inset = BrutalRowInset.of(context);
    RawSwipeAction wrap(BrutalSwipeAction a) => RawSwipeAction(
      label: brutalTextOf(a.label) ?? '',
      labelWidget: a.label,
      onPressed: a.onPressed,
      isDestructiveAction: a.isDestructiveAction,
      data: a,
    );
    // The row's box holds the moving row: dragged, it slides under its own
    // edge, never past it.
    return ClipRect(
      child: RawSwipeActions(
        startActions: [for (final a in startActions) wrap(a)],
        endActions: [for (final a in endActions) wrap(a)],
        actionExtent: 88,
        actionBuilder: (context, action, details) {
          final a = action.data! as BrutalSwipeAction;
          final pressed = details.states.contains(WidgetState.pressed);
          final layered = RawStyleOf(layers, details.states);
          final fill = action.isDestructiveAction
              ? c.danger
              : layered.backgroundColor ?? c.foreground;
          final words = action.isDestructiveAction
              ? c.onDanger
              : layered.foregroundColor ?? c.onColor(fill);
          return DecoratedBox(
            decoration: BoxDecoration(
              color: pressed ? c.paper : fill,
              border: BorderDirectional(
                start: BorderSide(
                  color:
                      layered.side?.color ??
                      layered.sideColor ??
                      theme.ruleColor,
                  width: theme.borderWidth,
                ),
              ),
            ),
            // The acts lay out from the row's edge (the end side reversed),
            // so an act's start is the side at the group's rule.
            child: Padding(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  EdgeInsetsDirectional.only(start: inset),
              child: BrutalCellMark(
                details.states,
                focus: pressed ? c.foreground : words,
                ink: pressed ? c.foreground : words,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (a.icon != null)
                        BrutalGlyphSlot(
                          a.icon!,
                          size: layered.iconSize ?? 20,
                          color: pressed ? c.foreground : words,
                        ),
                      brutalSlot(
                        a.label,
                        layered
                            .text(theme.textTheme.caption)
                            .copyWith(
                              color: pressed ? c.foreground : words,
                              decoration: details.armed
                                  ? TextDecoration.underline
                                  : null,
                              decorationThickness: 2,
                            ),
                        (w, s) => Text(
                          theme.letters(
                            w,
                            locale: Localizations.maybeLocaleOf(context),
                          ),
                          semanticsLabel: w,
                          maxLines: 1,
                          style: s,
                        ),
                        maxLines: 1,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
        child: ColoredBox(
          color: c.surface,
          child: inset == 0
              ? child
              : brutalToSides(
                  child,
                  inset,
                  keepsTextClear: child is BrutalListTile,
                ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<BrutalSwipeAction>('startActions', startActions))
      ..add(IterableProperty<BrutalSwipeAction>('endActions', endActions))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A scroll view that loads again when the user pulls it down.
///
/// A square fills while it is pulled, shows an arrow when it is far enough,
/// turns while [onRefresh] runs, and then shows a tick.
///
/// ```dart
/// BrutalPullToRefresh(onRefresh: reload, child: ListView(children: rows))
/// ```
class BrutalPullToRefresh extends StatelessWidget {
  /// A scroll view that calls [onRefresh].
  const BrutalPullToRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
    this.style,
  });

  /// Loads the content again. The square turns until the Future is done.
  final Future<void> Function() onRefresh;

  /// The scroll view.
  final Widget child;

  /// The style of the square, over [BrutalThemeData.pullToRefreshStyle].
  ///
  /// Uses `sideColor` for its border and `backgroundColor` for what fills it.
  /// Doesn't use `foregroundColor`, `padding` and `textStyle`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.pullToRefreshStyle], const {});
    return RawRefreshIndicator(
      onRefresh: onRefresh,
      indicatorBuilder: (context, details) {
        final armed = details.mode == RawRefreshIndicatorMode.armed;
        final Widget mark = switch (details.mode) {
          RawRefreshIndicatorMode.refresh => const BrutalSpinner(size: 20),
          RawRefreshIndicatorMode.done => brutalGlyph(
            context,
            RawGlyph.check,
            size: 20,
            color: c.paper,
          ),
          _ => brutalGlyph(
            context,
            BrutalGlyph.pull,
            size: 20,
            color: armed ? c.paper : c.foreground,
          ),
        };
        final solid = armed || details.mode == RawRefreshIndicatorMode.done;
        return SizedBox(
          height: details.extent,
          child: ClipRect(
            // It grows with the pull, whole: in less than its height it would be
            // pressed flat.
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.all(BrutalSpacing.small),
                  child: SizedBox.square(
                    dimension: layered.squareOf(40),
                    child: BrutalSurface(
                      decoration: layered.form(
                        BrutalSurfaceDecoration(
                          fill: solid ? c.foreground : c.surface,
                          border:
                              layered.side?.color ??
                              layered.sideColor ??
                              theme.ruleColor,
                          foreground: c.foreground,
                          shadow: theme.shadowColor,
                        ),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (!solid &&
                              details.mode == RawRefreshIndicatorMode.drag)
                            Align(
                              alignment: Alignment.bottomCenter,
                              child: FractionallySizedBox(
                                heightFactor: details.progress.clamp(0.0, 1.0),
                                widthFactor: 1,
                                child: ColoredBox(
                                  color: layered.backgroundColor ?? c.lead,
                                ),
                              ),
                            ),
                          mark,
                        ],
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<Future<void> Function()>.has('onRefresh', onRefresh),
      )
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// The items of a [BrutalTree], and which of them are open and selected.
///
/// Make it in a State and dispose it.
///
/// ```dart
/// final tree = BrutalTreeController<String>(roots: const ['Posters', 'Tickets'], childrenOf: (folder) => folders[folder] ?? const <String>[]);
/// ```
class BrutalTreeController<T extends Object> extends RawTreeController<T> {
  /// A tree that starts with [roots]. [childrenOf] gives the items inside each
  /// one.
  BrutalTreeController({
    required super.roots,
    required super.childrenOf,
    super.expanded,
    super.multiSelectionEnabled,
  });
}

/// Rows in several levels, each of which can hold others. A plus opens a row
/// and a minus closes it.
///
/// The up and down arrows go from row to row, right and left open and close
/// one, and Enter or Space selects it.
///
/// ```dart
/// BrutalTree<String>(controller: tree, labelOf: (folder) => folder)
/// ```
class BrutalTree<T extends Object> extends StatelessWidget {
  /// A tree with the items of [controller].
  const BrutalTree({
    super.key,
    required this.controller,
    required this.labelOf,
    this.iconOf,
    this.onActivate,
    this.semanticLabel,
    this.style,
  });

  /// The items, and which are open and selected.
  final BrutalTreeController<T> controller;

  /// The label of an item.
  final String Function(T node) labelOf;

  /// The icon of an item; null shows none.
  final Widget? Function(T node)? iconOf;

  /// Called for an item on Enter, or on a tap when it has no others inside.
  final ValueChanged<T>? onActivate;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [BrutalThemeData.treeStyle].
  ///
  /// Uses `backgroundColor` for a selected or pressed row, `foregroundColor`
  /// for the text of the others, the height of `minimumSize`, `padding`,
  /// `textStyle` and `iconSize`. Doesn't use `iconColor`, `sideColor`, `depth`,
  /// `shadows`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.treeStyle];
    return RawTree<T>(
      controller: controller,
      labelOf: labelOf,
      onActivate: onActivate,
      semanticLabel: semanticLabel,
      rowBuilder: (context, item) {
        final states = item.states;
        final lit = item.selected || states.contains(WidgetState.pressed);
        final layered = RawStyleOf(layers, {
          ...states,
          if (item.selected) WidgetState.selected,
        });
        final fill = lit
            ? layered.backgroundColor ?? c.foreground
            : c.foreground.withValues(alpha: 0);
        final ink = lit
            ? c.onColor(fill)
            : layered.foregroundColor ?? c.foreground;
        final outline = layered.outlineIn(theme);
        final side = layered.side;
        Decoration plate(Color fill) => outline == null && side == null
            ? BoxDecoration(color: fill)
            : ShapeDecoration(
                color: fill,
                shape: (outline ?? const RoundedRectangleBorder()).copyWith(
                  side: side ?? BorderSide.none,
                ),
              );
        final icon = iconOf?.call(item.row.node);
        final words = layered.text(theme.textTheme.body).copyWith(color: ink);
        // The row is this tall at the words' own size and grows with them, keeping the room it has above and below
        // them: at 200% text a row of fixed height cut the words' descenders.
        final height = layered.minimumSize?.height ?? theme.controlHeight - 4;
        final room =
            ((height - (words.fontSize ?? 14) * (words.height ?? 1.2)) / 2)
                .clamp(0.0, height / 2);
        // The parents' guides stand beside the row's plate, never on it: a chosen or focused row is marked from its own
        // indent, so each guide runs whole down the tree and no rule crosses the plate or its focus bar.
        return ConstrainedBox(
          constraints: layered.boxOf(BoxConstraints(minHeight: height)),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var d = 0; d < item.row.depth; d++)
                  SizedBox(
                    width: 24,
                    child: Center(
                      child: SizedBox(
                        width: theme.borderWidth,
                        height: double.infinity,
                        child: ColoredBox(color: c.textMuted),
                      ),
                    ),
                  ),
                Expanded(
                  // A row's plate, in a style's outline and side where it
                  // gives them.
                  child: DecoratedBox(
                    decoration: plate(fill),
                    child: BrutalCellMark(
                      states,
                      focus: ink,
                      ink: ink,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: 36,
                            child: item.hasChildren
                                ? MouseRegion(
                                    cursor: SystemMouseCursors.click,
                                    child: GestureDetector(
                                      onTap: item.toggle,
                                      behavior: HitTestBehavior.opaque,
                                      child: Center(
                                        child: _OpenCell(
                                          open: item.expanded,
                                          ink: ink,
                                          width: theme.borderWidth,
                                        ),
                                      ),
                                    ),
                                  )
                                : null,
                          ),
                          if (icon != null) ...[
                            Center(
                              child: BrutalGlyphSlot(
                                icon,
                                size: layered.iconSize ?? 18,
                                color: ink,
                              ),
                            ),
                            const SizedBox(width: BrutalSpacing.small),
                          ],
                          Expanded(
                            child: Padding(
                              padding:
                                  layered.padding(Directionality.of(context)) ??
                                  EdgeInsets.symmetric(vertical: room),
                              child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: Text(
                                  labelOf(item.row.node),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: words,
                                ),
                              ),
                            ),
                          ),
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<BrutalTreeController<T>>('controller', controller),
      )
      ..add(ObjectFlagProperty<String Function(T node)>.has('labelOf', labelOf))
      ..add(ObjectFlagProperty<Widget? Function(T node)>.has('iconOf', iconOf))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onActivate', onActivate))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

class _OpenCell extends StatelessWidget {
  const _OpenCell({required this.open, required this.ink, required this.width});

  final bool open;
  final Color ink;
  final double width;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 18,
    child: DecoratedBox(
      decoration: brutalFrame(BrutalTheme.of(context), ink, width),
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(width: 8, height: 2, child: ColoredBox(color: ink)),
          if (!open)
            SizedBox(width: 2, height: 8, child: ColoredBox(color: ink)),
        ],
      ),
    ),
  );
}
