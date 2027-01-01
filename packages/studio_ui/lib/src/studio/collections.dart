/// Components for many items or much content: [StudioDataTable],
/// [StudioScrollArea], [StudioSplitView], [StudioCarousel],
/// [StudioReorderableList], [StudioSwipeRow], [StudioPullToRefresh] and
/// [StudioTree].
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'parts/focus_light.dart';
import 'parts/group_pane.dart';
import 'button.dart';
import 'feedback.dart';
import 'surface.dart';
import 'theme.dart';
import 'wayfinding.dart';
import 'words.dart';
import 'lettering.dart';
import 'glyphs.dart';
import 'pointer_light.dart';

Color _ring(StudioColors c, Set<WidgetState> states) =>
    studioEdgeLight(c, states);

// The slot a lit row or a pressed one sits in, pressed into the glass.
StudioDecoration _slot(
  StudioColors c, {
  required bool shown,
  required double radius,
  Color? focus,
}) => StudioDecoration(
  fill: Color.lerp(c.displayLow, c.shadow, 0.06)!,
  fillLow: Color.lerp(c.display, c.shadow, 0.03)!,
  depth: StudioDepth.sunk,
  radius: radius,
  presence: shown ? 1 : 0,
  focus: focus ?? const Color(0x00000000),
);

/// A column of a [StudioDataTable].
class StudioDataColumn<R> extends RawDataColumn<R> {
  /// A column with [label], which can be sorted when it has a [sortKey].
  const StudioDataColumn({
    required super.id,
    required super.label,
    super.sortKey,
    super.numeric,
    this.flex = 1,
  });

  /// Its share of the width.
  final int flex;
}

/// The rows of a [StudioDataTable], with their sorting, selection and page.
class StudioTableController<R> extends RawDataTableController<R> {
  /// A controller for [rows] and [columns].
  StudioTableController({
    required super.rows,
    required List<StudioDataColumn<R>> super.columns,
    super.rowKey,
    super.pageSize,
    super.filter,
  });
}

/// A table whose rows can be sorted, selected and shown in pages. A press on a
/// column's name sorts by it. With [detailBuilder] a row opens to show more
/// below it.
///
/// The up and down arrow keys move between the rows, left and right close and
/// open one, Space selects it and Enter calls [onActivate].
///
/// ```dart
/// StudioDataTable<Map<String, String>>(controller: table, cell: (row, id) => row[id] ?? '')
/// ```
class StudioDataTable<R> extends StatelessWidget {
  /// A table with the rows of [controller].
  const StudioDataTable({
    super.key,
    required this.controller,
    required this.cell,
    this.cellBuilder,
    this.selectable = true,
    this.detailBuilder,
    this.onActivate,
    this.emptyText,
    this.style,
  });

  /// The rows and columns, with their sorting, selection and page.
  final StudioTableController<R> controller;

  /// The text of a cell.
  final String Function(R row, String columnId) cell;

  /// Builds a cell in place of the text of [cell], as a tag or a light; null
  /// keeps the text.
  final Widget? Function(BuildContext context, R row, String columnId)?
  cellBuilder;

  /// Whether rows can be selected.
  final bool selectable;

  /// Builds what a row shows when it is opened, over the whole width; null for
  /// a row with nothing more. Open rows stay open when the table is sorted or
  /// shows another page.
  final Widget? Function(BuildContext context, R row)? detailBuilder;

  /// Called with a row on Enter, or on a press when rows aren't [selectable].
  final ValueChanged<R>? onActivate;

  /// The text of an empty table; null uses
  /// [StudioLocalizations.dataTableEmptyLabel], "Nothing to show".
  final String? emptyText;

  /// Its style, over [StudioComponentThemes.dataTable].
  ///
  /// Doesn't use `iconColor` and `iconSize`. Also uses `motion`.
  final StudioStyle? style;

  static const double _box = 44;
  static const double _opener = 32;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final layers = [style, theme.components.dataTable];
    final frame = RawStyleOf(layers, const {});
    StudioDataColumn<R> col(RawDataColumn<R> column) =>
        column as StudioDataColumn<R>;
    // In large text words get half as much again as numbers, for the longest of
    // them to stay whole on a phone.
    final large = MediaQuery.textScalerOf(context).scale(1) > 1.5;
    int flex(RawDataColumn<R> column) =>
        col(column).flex *
        (!large
            ? 1
            : column.numeric
            ? 2
            : 3);
    final opens = detailBuilder != null;
    final direction = Directionality.of(context);
    final cellPad =
        frame.padding(direction) ??
        const EdgeInsets.symmetric(
          horizontal: StudioSpacing.medium,
          vertical: StudioSpacing.medium,
        );
    // The first column stands close to the wedge, whose own room keeps the two
    // apart.
    EdgeInsets pad(RawDataColumn<R> column) =>
        !opens || !identical(column, controller.columns.first)
        ? cellPad
        : direction == TextDirection.rtl
        ? cellPad.copyWith(right: StudioSpacing.tight)
        : cellPad.copyWith(left: StudioSpacing.tight);
    // The wedge a press opens the row by; a row with nothing inside keeps its
    // room. The row itself says whether it is open.
    Widget opener(RawDataRowDetails<R> row) => SizedBox(
      width: _opener,
      child: switch (row.toggleExpanded) {
        null => null,
        final toggle => ExcludeSemantics(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: toggle,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: Center(child: _Wedge(open: row.isExpanded)),
            ),
          ),
        ),
      },
    );
    Widget line() => Container(height: 1, color: c.displayLine);
    Widget lamp(bool on, {bool some = false}) => SizedBox(
      width: _box,
      child: Center(
        child: some
            ? Container(width: 8, height: 2, color: c.indicator)
            : StudioLamp(on: on, size: 8),
      ),
    );
    final table = RawDataTable<R>(
      controller: controller,
      selectable: selectable,
      onActivate: onActivate,
      detailBuilder: detailBuilder,
      motion: theme.motion.move,
      // Under the row's words, on the same glass.
      detailRowBuilder: (context, row, detail, animation) => SizeTransition(
        sizeFactor: animation,
        alignment: Alignment.topCenter,
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: _opener + (selectable ? _box : 0) + StudioSpacing.tight,
            end: StudioSpacing.regular,
            top: StudioSpacing.tight,
            bottom: StudioSpacing.regular,
          ),
          child: SizedBox(
            width: double.infinity,
            child: DefaultTextStyle.merge(
              style: t.secondary.copyWith(color: c.onDisplay),
              child: StudioGroundScope(
                ground: StudioGround.glass,
                child: detail,
              ),
            ),
          ),
        ),
      ),
      headerBuilder: (context, column, sort, states) => AnimatedStudioSurface(
        motion: StudioTheme.of(context).motion.lamp,
        decoration: _slot(
          c,
          radius: StudioTheme.of(context).radiusSmall,
          shown: states.contains(WidgetState.pressed),
          focus: _ring(c, states),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _box),
          child: Padding(
            padding: pad(column),
            child: Row(
              mainAxisAlignment: column.numeric
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.start,
              children: [
                // A head wider than its column is set smaller, never cut.
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: StudioLegend(
                      Text(column.label),
                      color: sort == null ? c.onDisplayMuted : c.onDisplay,
                    ),
                  ),
                ),
                if (column.sortable) ...[
                  const SizedBox(width: StudioSpacing.tight),
                  StudioGlyph(
                    switch (sort) {
                      RawSortDirection.ascending => RawGlyph.sortAscending,
                      RawSortDirection.descending => RawGlyph.sortDescending,
                      null => RawGlyph.sortable,
                    },
                    size: StudioIconSizes.small,
                    color: sort == null ? c.onDisplayMuted : c.litLegend,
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
              if (opens) const SizedBox(width: _opener),
              if (selectable)
                RawButton(
                  onPressed: controller.pageRows.isEmpty
                      ? null
                      : controller.togglePage,
                  semanticLabel: StudioLocalizations.of(context)
                      .dataTableSelectPageLabel,
                  checked: page == RawDataTableSelection.all,
                  mixed: page == RawDataTableSelection.some,
                  builder: (context, states, _) => AnimatedStudioSurface(
                    decoration: _slot(
                      c,
                      radius: StudioTheme.of(context).radiusSmall,
                      shown: states.contains(WidgetState.pressed),
                      focus: _ring(c, states),
                    ),
                    child: lamp(
                      page == RawDataTableSelection.all,
                      some: page == RawDataTableSelection.some,
                    ),
                  ),
                ),
              for (final (i, cellWidget) in cells.indexed)
                Expanded(flex: flex(controller.columns[i]), child: cellWidget),
            ],
          ),
        );
      },
      cellBuilder: (context, row, column) {
        final own = cellBuilder?.call(context, row, column.id);
        if (own != null) {
          return Padding(
            padding: pad(column),
            child: Align(
              alignment: column.numeric
                  ? AlignmentDirectional.topEnd
                  : AlignmentDirectional.topStart,
              heightFactor: 1,
              child: own,
            ),
          );
        }
        final text = Text(
          cell(row, column.id),
          textAlign: column.numeric ? TextAlign.end : TextAlign.start,
          maxLines: column.numeric ? 1 : null,
          softWrap: !column.numeric,
          style: frame
              .text(t.body)
              .copyWith(
                fontFeatures: column.numeric
                    ? const [FontFeature.tabularFigures()]
                    : null,
              ),
        );
        // A figure is one line: in a narrow column it is set smaller,
        // never broken.
        return Padding(
          padding: pad(column),
          child: column.numeric
              ? FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerEnd,
                  child: text,
                )
              : text,
        );
      },
      rowBuilder: (context, row, cells) {
        final layered = RawStyleOf(layers, {
          ...row.states,
          if (row.selected) WidgetState.selected,
        });
        final ink = layered.foregroundColor ?? c.onDisplay;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            line(),
            AnimatedStudioSurface(
              style: layered,
              states: layered.states,
              motion: StudioTheme.of(context).motion.lamp,
              decoration: _slot(
                c,
                radius: StudioTheme.of(context).radiusSmall,
                shown:
                    row.selected ||
                    row.states.contains(WidgetState.pressed) ||
                    row.states.contains(WidgetState.hovered),
                focus: _ring(c, row.states),
              ),
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  color: ink,
                  fontWeight: row.selected ? FontWeight.w600 : null,
                ),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (opens) opener(row),
                      if (selectable)
                        ExcludeSemantics(child: lamp(row.selected)),
                      for (final (i, cellWidget) in cells.indexed)
                        Expanded(
                          flex: flex(controller.columns[i]),
                          // Figures stand at the column's end, words at its
                          // start.
                          child: Align(
                            alignment: col(controller.columns[i]).numeric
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
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // A style's sizes hold the glass; its outline, rim, relief and
          // shadows are the glass's.
          ConstrainedBox(
            constraints: frame.box(Size.zero),
            child: StudioSurface(
              decoration: frame.frameOn(
                c.displayDecoration.copyWith(
                  radius: StudioTheme.of(context).radiusDisplay,
                  fill: frame.backgroundColor,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(StudioMetrics.recessInset),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DefaultTextStyle.merge(
                      style: t.body.copyWith(color: c.onDisplay),
                      child: table,
                    ),
                    if (controller.pageRows.isEmpty) ...[
                      line(),
                      Padding(
                        padding: const EdgeInsets.all(StudioSpacing.regular),
                        child: Text(
                          emptyText ??
                              StudioLocalizations.of(context)
                                  .dataTableEmptyLabel,
                          style: t.secondary.copyWith(color: c.onDisplayMuted),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (controller.pageSize != null && controller.pageCount > 1) ...[
            const SizedBox(height: StudioSpacing.medium),
            Row(
              children: [
                Expanded(
                  child: Text(
                    // Counts are plurals in the app's language.
                    selectable && controller.selectedCount > 0
                        ? RawWidgetsLocalizations.of(context)
                              .selectedRowCountTitle(controller.selectedCount)
                        : StudioLocalizations.of(context)
                              .rowCount(controller.filteredRows.length),
                    style: t.secondary.copyWith(color: c.legendMuted),
                  ),
                ),
                StudioPagination(
                  page: controller.page + 1,
                  pageCount: controller.pageCount,
                  onChanged: (p) => controller.goToPage(p - 1),
                ),
              ],
            ),
          ],
        ],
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

/// A scrolling area with a scroll bar that always shows when there is more to
/// scroll to. The arrow keys, Page Up and Page Down scroll it too.
///
/// ```dart
/// StudioScrollArea(controller: scroll, child: ListView(controller: scroll, children: rows))
/// ```
class StudioScrollArea extends StatelessWidget {
  /// A scroll bar for [child], which scrolls with [controller].
  const StudioScrollArea({
    super.key,
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.semanticLabel,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.scrollArea].
  ///
  /// Also uses `motion`.
  final StudioStyle? style;

  /// The scroll controller of [child].
  final ScrollController controller;

  /// The scrolling widget.
  final Widget child;

  /// The direction it scrolls in.
  final Axis axis;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.scrollArea,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final c = StudioTheme.of(context).colors;
    return RawScrollArea(
      controller: controller,
      axis: axis,
      semanticLabel: semanticLabel,
      thickness: 12,
      // A slot and its cap stand whenever there is more to scroll: gear
      // does not hide its controls.
      visibility: RawScrollbarVisibility.always,
      trackBuilder: (context, thumb) => AnimatedOpacity(
        opacity: thumb.visible ? 1 : 0,
        duration: const Duration(milliseconds: 160),
        child: Center(
          child: Container(
            width: thumb.axis == Axis.vertical ? 4 : null,
            height: thumb.axis == Axis.vertical ? null : 4,
            decoration: BoxDecoration(
              color: c.slot,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
      thumbBuilder: (context, thumb) {
        final held = thumb.states.contains(WidgetState.pressed);
        return AnimatedOpacity(
          opacity: thumb.visible ? 1 : 0,
          duration: const Duration(milliseconds: 160),
          child: Padding(
            padding: const EdgeInsets.all(StudioSpacing.hair),
            child: StudioSurface(
              decoration:
                  RawStyleOf([
                    style,
                    StudioTheme.of(context).components.scrollArea,
                  ], const {}).reliefOn(
                    StudioDecoration(
                      fill: c.cap,
                      fillLow: c.capLow,
                      depth: StudioDepth.raised,
                      radius: 4,
                      travel: held ? 0.5 : 0,
                      brushed: true,
                    ),
                  ),
            ),
          ),
        );
      },
      // The frame is only its focus ring: the area lies on the glass it
      // scrolls in, and a face of its own would shade it.
      frameBuilder: (context, states, area) => AnimatedStudioSurface(
        decoration:
            RawStyleOf([
              style,
              StudioTheme.of(context).components.scrollArea,
            ], states).reliefOn(
              StudioDecoration(
                fill: const Color(0x00000000),
                fillLow: const Color(0x00000000),
                depth: StudioDepth.level,
                presence: 0,
                radius: StudioTheme.of(context).radiusSmall,
                focus: states.contains(WidgetState.focused)
                    ? c.focusRing
                    : c.focusRing.withValues(alpha: 0),
              ),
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

/// Two panes with a handle between them to change their sizes. The arrow keys
/// move the handle too.
///
/// ```dart
/// StudioSplitView(first: episodes, second: notes, initialFraction: 0.4)
/// ```
class StudioSplitView extends StatelessWidget {
  /// [first] and [second], divided along [axis].
  const StudioSplitView({
    super.key,
    required this.first,
    required this.second,
    this.axis = Axis.horizontal,
    this.initialFraction = 0.5,
    this.minFirst = 160,
    this.minSecond = 160,
    this.onChanged,
    this.semanticLabel,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.splitView].
  ///
  /// Also uses `motion`.
  final StudioStyle? style;

  /// The pane at the start, or at the top.
  final Widget first;

  /// The pane at the end, or at the bottom.
  final Widget second;

  /// Whether they are side by side ([Axis.horizontal]) or one above the other.
  final Axis axis;

  /// The part of the space the first pane has at first, from 0 to 1.
  final double initialFraction;

  /// The least width of the first pane, or its least height.
  final double minFirst;

  /// The least width of the second pane, or its least height.
  final double minSecond;

  /// Called with the new part of the first pane as the handle moves.
  final ValueChanged<double>? onChanged;

  /// The name of the handle for a screen reader; null says "Resize the panes"
  /// in the user's language.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.splitView,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final c = StudioTheme.of(context).colors;
    return RawSplitView(
      first: first,
      second: second,
      axis: axis,
      initialFraction: initialFraction,
      minFirst: minFirst,
      minSecond: minSecond,
      onChanged: onChanged,
      semanticLabel:
          semanticLabel ?? StudioLocalizations.of(context).splitViewGripLabel,
      dividerThickness: 3,
      hitExtent: 16,
      dividerBuilder: (context, states, axis) {
        final along = axis == Axis.horizontal;
        final held = states.contains(WidgetState.pressed);
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            // The groove: a dark line with a lit edge beside it.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: along
                      ? Border(
                          left: BorderSide(color: c.groove, width: 2),
                          right: BorderSide(color: c.edgeLight),
                        )
                      : Border(
                          top: BorderSide(color: c.groove, width: 2),
                          bottom: BorderSide(color: c.edgeLight),
                        ),
                ),
              ),
            ),
            OverflowBox(
              maxWidth: along ? 12 : 36,
              maxHeight: along ? 36 : 12,
              child: SizedBox(
                width: along ? 12 : 36,
                height: along ? 36 : 12,
                child: AnimatedStudioSurface(
                  decoration:
                      RawStyleOf([
                        style,
                        StudioTheme.of(context).components.splitView,
                      ], states).reliefOn(
                        StudioDecoration(
                          fill: c.cap,
                          fillLow: c.capLow,
                          depth: StudioDepth.raised,
                          radius: StudioTheme.of(context).radiusCap,
                          travel: held ? 0.5 : 0,
                          brushed: true,
                          focus: _ring(c, states),
                        ),
                      ),
                  child: Center(
                    child: Container(
                      width: along ? 2 : 16,
                      height: along ? 16 : 2,
                      color: held ? c.indicator : c.legendMuted,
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

/// Slides to swipe through, one at a time, with buttons for the previous and
/// the next one and a light for each.
///
/// ```dart
/// StudioCarousel(itemCount: covers.length, itemBuilder: (context, i) => covers[i], semanticLabel: 'Featured shows')
/// ```
class StudioCarousel extends StatelessWidget {
  /// A carousel with [itemCount] slides.
  const StudioCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.aspectRatio = 16 / 9,
    this.semanticLabel,
    this.controller,
    this.onPageChanged,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.carousel].
  final StudioStyle? style;

  /// How many slides there are.
  final int itemCount;

  /// Builds a slide.
  final IndexedWidgetBuilder itemBuilder;

  /// The width of a slide divided by its height.
  final double aspectRatio;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Moves the carousel from outside, as a [PageController] does a [PageView],
  /// and tells which slide shows. You create it and dispose it.
  ///
  /// ```dart
  /// StudioCarousel(
  ///   controller: pager,
  ///   itemCount: 3,
  ///   itemBuilder: (context, index) => Text('Photo $index'),
  /// )
  /// ```
  final RawCarouselController? controller;

  /// Called with the index of the slide that comes into view.
  final ValueChanged<int>? onPageChanged;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.carousel,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final c = StudioTheme.of(context).colors;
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
            child: StudioSurface(
              decoration:
                  RawStyleOf([
                    style,
                    StudioTheme.of(context).components.carousel,
                  ], const {}).reliefOn(
                    c.displayDecoration.copyWith(
                      radius: StudioTheme.of(context).radiusDisplay,
                      focus: controls.focused
                          ? c.focusRing
                          : c.focusRing.withValues(alpha: 0),
                    ),
                  ),
              child: Padding(
                padding: const EdgeInsets.all(StudioMetrics.recessInset),
                child: RawClipRRect(
                  borderRadius: BorderRadius.circular(
                    StudioTheme.of(context).radiusDisplay -
                        StudioMetrics.recessInset,
                  ),
                  child: viewport,
                ),
              ),
            ),
          ),
          const SizedBox(height: StudioSpacing.medium),
          Row(
            children: [
              StudioIconButton(
                icon: const StudioGlyph(RawGlyph.chevronStart),
                tooltip: StudioLocalizations.of(context).previousSlideLabel,
                onPressed: controls.previous,
              ),
              Expanded(
                child: Center(
                  child: StudioPageDots(
                    count: controls.count,
                    index: controls.page,
                    onChanged: controls.goToPage,
                  ),
                ),
              ),
              StudioIconButton(
                icon: const StudioGlyph(RawGlyph.chevronEnd),
                tooltip: StudioLocalizations.of(context).nextSlideLabel,
                onPressed: controls.next,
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
    properties.add(IntProperty('itemCount', itemCount));
  }
}

// A knurled grip: three short grooves to take hold of.
class _Grip extends StatelessWidget {
  const _Grip();

  @override
  Widget build(BuildContext context) {
    final c = StudioTheme.of(context).colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++) ...[
          if (i > 0) const SizedBox(height: StudioMetrics.lip),
          Container(width: 16, height: 1.5, color: c.groove),
          Container(width: 16, height: 1, color: c.edgeLight),
        ],
      ],
    );
  }
}

/// A list whose rows can be moved. Drag a row by the handle at its start, or
/// anywhere after a long press. A screen reader has actions to move it up and
/// down.
///
/// ```dart
/// StudioReorderableList<String>(items: queue, labelOf: (s) => s, onReorder: (from, to) => setState(() => queue.insert(to, queue.removeAt(from))), itemBuilder: (context, s) => Text(s))
/// ```
class StudioReorderableList<T extends Object> extends StatelessWidget {
  /// A list of [items].
  const StudioReorderableList({
    super.key,
    required this.items,
    required this.onReorder,
    required this.itemBuilder,
    required this.labelOf,
    this.shrinkWrap = true,
  });

  /// The items, in order.
  final List<T> items;

  /// Called to move the item at `from` to `to`.
  final void Function(int from, int to) onReorder;

  /// Builds the content of a row.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// The name of an item, for a screen reader.
  final String Function(T item) labelOf;

  /// Whether the list is only as high as its rows.
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final night = c.brightness == Brightness.dark;
    final rowHeight = theme.controlHeight + 8;
    return StudioSurface(
      decoration: c.displayDecoration.copyWith(radius: theme.radiusDisplay),
      child: Padding(
        padding: const EdgeInsets.all(StudioMetrics.recessInset),
        child: RawReorderableList<T>(
          items: items,
          onReorder: onReorder,
          labelOf: labelOf,
          shrinkWrap: shrinkWrap,
          // The lifted row keeps the corners of the glass's inner wall, so
          // at either end of the list it follows the well.
          proxyDecorator: (child, index, animation) => AnimatedBuilder(
            animation: animation,
            builder: (context, _) => DecoratedBox(
              decoration: RawBoxDecoration(
                borderRadius: BorderRadius.circular(
                  StudioTheme.of(context).radiusDisplay -
                      StudioMetrics.recessInset,
                ),
                boxShadow: [
                  BoxShadow(
                    color: c.shadow.withValues(
                      alpha: (night ? 0.6 : 0.25) * animation.value,
                    ),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: StudioSurface(
                decoration: c.displayDecoration.copyWith(
                  radius: theme.radiusDisplay - StudioMetrics.recessInset,
                ),
                // The rule above the row stays in the list: across the
                // lifted glass it would run past its round corners.
                child: _Lifted(child: child),
              ),
            ),
          ),
          itemBuilder: (context, item, reorder) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (reorder.index > 0) const _Rule(),
              DefaultTextStyle.merge(
                style: theme.textTheme.body.copyWith(color: c.onDisplay),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: rowHeight),
                  child: Row(
                    children: [
                      reorder.buildHandle(
                        // The keyboard's focus: the grip's edge lit amber,
                        // warming half-way under a pointer.
                        (context, states, grip) => SizedBox(
                          width: RawTapTargets.of(context).sizeOn().width,
                          height: rowHeight,
                          child: Center(
                            child: StudioFocusLight(
                              edge: studioEdgeLight(c, states),
                              radius: StudioMetrics.recessInset * 2,
                              child: grip!,
                            ),
                          ),
                        ),
                        child: const SizedBox.square(
                          dimension: 32,
                          child: Center(child: _Grip()),
                        ),
                      ),
                      Expanded(child: itemBuilder(context, item)),
                      const SizedBox(width: StudioSpacing.regular),
                    ],
                  ),
                ),
              ),
            ],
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

/// An action behind a [StudioSwipeRow].
@immutable
class StudioSwipeAction {
  /// An action with [label].
  const StudioSwipeAction({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
  });

  /// Its label.
  final Widget label;

  /// Called when it is chosen.
  final VoidCallback onPressed;

  /// Its icon.
  final Widget? icon;

  /// Whether it destroys something; its label and icon are then red.
  final bool isDestructiveAction;
}

// A swipe action's key, across.
const double _swipeKeyExtent = 88;

/// A row with actions behind it, which a swipe shows. A swipe all the way does
/// the first one. A screen reader offers them as actions of the row.
///
/// In a [StudioListGroup] it looks as the other rows do. Elsewhere it has a
/// surface of its own; in a [StudioDisplay], put [StudioMetrics.recessInset]
/// round it, and its corners follow those of the display.
///
/// ```dart
/// StudioSwipeRow(endActions: [StudioSwipeAction(label: Text('Delete'), icon: const Icon(LucideIcons.trash2), isDestructiveAction: true, onPressed: delete)], child: row)
/// ```
class StudioSwipeRow extends StatelessWidget {
  /// [child] with actions behind it.
  const StudioSwipeRow({
    super.key,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
    this.style,
  });

  /// Its style, over [StudioComponentThemes.swipeRow].
  ///
  /// Also uses `motion`.
  final StudioStyle? style;

  /// The row.
  final Widget child;

  /// The actions that a swipe toward the end shows.
  final List<StudioSwipeAction> startActions;

  /// The actions that a swipe toward the start shows.
  final List<StudioSwipeAction> endActions;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.swipeRow,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    RawSwipeAction wrap(StudioSwipeAction a) => RawSwipeAction(
      label: (studioPlainText(a.label) ?? ''),
      onPressed: a.onPressed,
      isDestructiveAction: a.isDestructiveAction,
      data: a,
    );
    // On a group's pane the row is the pane's: square, see-through, the
    // group rounding and clipping its rows (a row with corners of its own
    // shows them where it meets its neighbour), the metal only where the
    // row has slid from.
    final onPane = StudioGroupPane.around(context);
    // The row's corners: a display's glass less the recess it stands in, so
    // the row is concentric with the well round it.
    final swipeRadius = theme.radiusDisplay - StudioMetrics.recessInset;
    final corners = BorderRadius.all(Radius.circular(swipeRadius));
    // The metal it uncovers follows the well's inner wall; the plate keeps
    // its own round corners as it slides, the metal running on under them.
    final swipe = RawSwipeActions(
      startActions: [for (final a in startActions) wrap(a)],
      endActions: [for (final a in endActions) wrap(a)],
      actionExtent: _swipeKeyExtent,
      underlap: onPane ? 0 : swipeRadius,
      actionBuilder: (context, action, details) {
        final a = action.data! as StudioSwipeAction;
        final pressed = details.states.contains(WidgetState.pressed);
        final ink = action.isDestructiveAction ? c.dangerLegend : c.onKey;
        // The key stands whole in the metal, anchored at the row's outer
        // edge: the sliding row uncovers it, never squeezes it. The actions
        // are laid out from the row's edge on either side, so that edge is
        // their start.
        return ColoredBox(
          color: c.panelLow,
          child: ClipRect(
            child: OverflowBox(
              minWidth: _swipeKeyExtent,
              maxWidth: _swipeKeyExtent,
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.all(StudioSpacing.tight),
                child: AnimatedStudioSurface(
                  decoration:
                      RawStyleOf([
                        style,
                        StudioTheme.of(context).components.swipeRow,
                      ], details.states).reliefOn(
                        c.keyDecoration.copyWith(
                          radius: StudioTheme.of(context).radiusKey,
                          travel: pressed || details.armed ? 1 : 0,
                          foreground: ink,
                          focus: _ring(c, details.states),
                        ),
                      ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (a.icon != null)
                          IconTheme.merge(
                            data: IconThemeData(
                              size: StudioIconSizes.regular,
                              color: ink,
                            ),
                            child: a.icon!,
                          ),
                        const SizedBox(height: StudioSpacing.tight),
                        // A long word is set smaller rather than cut.
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              StudioLamp(
                                on: details.armed,
                                size: 5,
                                color: action.isDestructiveAction
                                    ? c.danger
                                    : null,
                              ),
                              const SizedBox(width: StudioSpacing.tight),
                              StudioSlotText(
                                a.label,
                                maxLines: 1,
                                style: theme.textTheme.caption.copyWith(
                                  color: ink,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      // The row is glass: it slides whole over the metal it uncovers.
      child: onPane
          ? child
          : RawClipRRect(
              borderRadius: corners,
              child: ColoredBox(color: c.display, child: child),
            ),
    );
    return onPane ? swipe : RawClipRRect(borderRadius: corners, child: swipe);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('startActions', startActions.length))
      ..add(IntProperty('endActions', endActions.length));
  }
}

// The hairline between two rows of a reorderable list; a lifted row leaves
// it behind (its room stays, so the row keeps its height as it lifts).
class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 1,
    child: context.dependOnInheritedWidgetOfExactType<_Lifted>() != null
        ? null
        : ColoredBox(color: StudioTheme.of(context).colors.displayLine),
  );
}

// Marks a reorderable list's row as lifted, riding in the overlay.
class _Lifted extends InheritedWidget {
  const _Lifted({required super.child});

  @override
  bool updateShouldNotify(_Lifted oldWidget) => false;
}

/// Refreshes a list when it is pulled down. A ring of lights fills as it is
/// pulled, turns while [onRefresh] runs and then shows a check mark. A screen
/// reader has an action to refresh.
///
/// ```dart
/// StudioPullToRefresh(onRefresh: reload, child: ListView(children: rows))
/// ```
class StudioPullToRefresh extends StatelessWidget {
  /// [child], refreshed by [onRefresh].
  const StudioPullToRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  /// Refreshes the list. The ring turns until it completes.
  final Future<void> Function() onRefresh;

  /// The scrolling list.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = StudioTheme.of(context).colors;
    return RawRefreshIndicator(
      onRefresh: onRefresh,
      indicatorBuilder: (context, details) {
        final Widget mark = switch (details.mode) {
          RawRefreshIndicatorMode.refresh => const StudioSpinner(size: 24),
          RawRefreshIndicatorMode.done => StudioGlyph(
            RawGlyph.check,
            size: StudioIconSizes.regular,
            color: c.readoutLit,
          ),
          _ => StudioLampRing(
            lit: details.mode == RawRefreshIndicatorMode.armed
                ? 1
                : details.progress.clamp(0.0, 1.0),
            size: 24,
          ),
        };
        return SizedBox(
          height: details.extent,
          child: ClipRect(
            // It grows with the pull, whole: in less than its height it would be
            // pressed flat.
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.all(StudioSpacing.small),
                  child: SizedBox.square(
                    dimension: 40,
                    child: StudioSurface(
                      decoration: c.readoutDecoration.copyWith(radius: 20),
                      child: Center(child: mark),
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

/// The nodes of a [StudioTree], and which are open and selected.
class StudioTreeController<T extends Object> extends RawTreeController<T> {
  /// A controller for the nodes in [roots].
  StudioTreeController({
    required super.roots,
    required super.childrenOf,
    super.expanded,
    super.multiSelectionEnabled,
  });
}

/// A tree: rows that open to show the rows inside them. A press on such a row
/// opens and closes it. The arrow keys move through the tree and open and close
/// the rows, and Enter calls [onActivate].
///
/// ```dart
/// StudioTree<String>(controller: folders, labelOf: (path) => path.split('/').last)
/// ```
class StudioTree<T extends Object> extends StatelessWidget {
  /// A tree of the nodes of [controller].
  const StudioTree({
    super.key,
    required this.controller,
    required this.labelOf,
    this.iconOf,
    this.labelBuilder,
    this.onActivate,
    this.semanticLabel,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.tree].
  ///
  /// Also uses `motion`.
  final StudioStyle? style;

  /// The nodes, and which are open and selected.
  final StudioTreeController<T> controller;

  /// The label of a node, which is also its name for a screen reader and for
  /// finding it by typing.
  final String Function(T node) labelOf;

  /// Builds the label of a node in place of the text of [labelOf], for the
  /// states of its row. A [Text] in it gets the row's text style.
  final Widget Function(BuildContext context, T node, Set<WidgetState> states)?
  labelBuilder;

  /// The icon of a node; null for none.
  final Widget? Function(T node)? iconOf;

  /// Called with a node on Enter, or on a press on one without nodes inside.
  final ValueChanged<T>? onActivate;

  /// The name for a screen reader.
  final String? semanticLabel;

  // A row's wedge column, and the step each level is set in by: the line
  // stands under the wedge's centre, 7.5 px clear of the slot after it.
  static const double _wedge = 32;
  static const double _step = 24;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.tree,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    return RawTree<T>(
      controller: controller,
      labelOf: labelOf,
      onActivate: onActivate,
      semanticLabel: semanticLabel,
      rowBuilder: (context, item) {
        final states = item.states;
        final icon = iconOf?.call(item.row.node);
        // The rows under a row are set in a step each, an engraved line
        // standing under the wedge of each row above; the slot of a hover,
        // a choice or a focus starts after the step, clear of the lines, as
        // tall as a top row's and padded as it is.
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var d = 0; d < item.row.depth; d++)
                SizedBox(
                  width: _step,
                  child: Container(
                    margin: const EdgeInsetsDirectional.only(
                      start: _wedge / 2 - 0.5,
                      end: _step - _wedge / 2 - 0.5,
                    ),
                    color: c.groove,
                  ),
                ),
              Expanded(
                child: AnimatedStudioSurface(
                  motion: StudioTheme.of(context).motion.lamp,
                  decoration:
                      RawStyleOf([
                        style,
                        StudioTheme.of(context).components.tree,
                      ], states).reliefOn(
                        c.recessDecoration.copyWith(
                          radius: theme.radiusSmall,
                          presence:
                              item.selected ||
                                  states.contains(WidgetState.pressed) ||
                                  states.contains(WidgetState.hovered)
                              ? 1
                              : 0,
                          focus: _ring(c, states),
                        ),
                      ),
                  // A row is a little under a key's height, never under a
                  // finger's floor where a finger reaches it.
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: math.max(
                        theme.controlHeight - 4,
                        RawTapTargets.of(context).sizeOn().height,
                      ),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: _wedge,
                          child: item.hasChildren
                              ? MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  child: GestureDetector(
                                    onTap: item.toggle,
                                    behavior: HitTestBehavior.opaque,
                                    // Turned, then mirrored: open points
                                    // down in both reading directions, and
                                    // closed toward the reading direction.
                                    child: Center(
                                      child: _Wedge(open: item.expanded),
                                    ),
                                  ),
                                )
                              : null,
                        ),
                        if (icon != null) ...[
                          IconTheme.merge(
                            data: IconThemeData(
                              size: StudioIconSizes.medium,
                              color: c.legendMuted,
                            ),
                            child: icon,
                          ),
                          const SizedBox(width: StudioSpacing.small),
                        ],
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: StudioSpacing.hair,
                            ),
                            child: StudioSlotText(
                              labelBuilder?.call(
                                    context,
                                    item.row.node,
                                    states,
                                  ) ??
                                  Text(labelOf(item.row.node)),
                              style: theme.textTheme.body.copyWith(
                                color: c.legend,
                                fontWeight: item.selected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            end: StudioSpacing.medium,
                          ),
                          child: StudioLamp(on: item.selected, size: 6),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// A row's wedge: toward its words while shut, down while open, in both reading
// directions.
class _Wedge extends StatelessWidget {
  const _Wedge({required this.open});

  final bool open;

  @override
  Widget build(BuildContext context) => Transform.flip(
    // Turned, then mirrored.
    flipX: Directionality.of(context) == TextDirection.rtl,
    child: AnimatedRotation(
      turns: open ? 0 : -0.25,
      duration: rawReduceMotionOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 140),
      child: StudioGlyph(
        RawGlyph.expand,
        size: StudioIconSizes.small,
        color: StudioTheme.of(context).colors.legendMuted,
      ),
    ),
  );
}
