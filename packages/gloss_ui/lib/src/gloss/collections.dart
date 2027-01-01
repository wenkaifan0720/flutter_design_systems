/// The data table, scroll area, split view, carousel, reorderable list, swipe
/// actions, pull to refresh and the tree.
library;

import 'parts/part_style.dart';

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'button.dart';
import 'display.dart';
import 'feedback.dart';
import 'parts/chevron.dart';
import 'parts/glaze_state.dart';
import 'parts/menu_parts.dart'
    show glossKeyedGlow, glossLitFloor, glossRowGlaze;
import 'parts/socket_rim.dart';
import 'surface.dart';
import 'parts/content.dart';
import 'parts/glyph.dart';
import 'theme.dart';
import 'wayfinding.dart';
import 'parts/corners.dart';

/// A column of a [GlossDataTable].
class GlossDataColumn<R> extends RawDataColumn<R> {
  /// A column [id] with the heading [label].
  const GlossDataColumn({
    required super.id,
    required super.label,
    super.labelWidget,
    super.sortKey,
    super.numeric,
    this.flex = 1,
  });

  /// Its share of the width.
  final int flex;
}

/// The rows of a [GlossDataTable] and how they are sorted, filtered, paged and
/// selected. Create it in a State and dispose it there.
class GlossTableController<R> extends RawDataTableController<R> {
  /// A controller over [rows] in [columns].
  GlossTableController({
    required super.rows,
    required List<GlossDataColumn<R>> super.columns,
    super.rowKey,
    super.pageSize,
    super.filter,
  });
}

/// The checkbox of a row, mixed when some rows are selected.
Widget _tick(
  GlossColors c, {
  required double corner,
  required bool on,
  bool some = false,
}) => SizedBox.square(
  dimension: 20,
  child: AnimatedGlossSurface(
    // To Gloss's own 6, as a checkbox holds its corner.
    decoration: on || some
        ? GlossSurfaceDecoration.gel(
            c,
            radius: math.min(corner, 6),
          ).copyWith(lift: 0.4)
        : GlossSurfaceDecoration.well(
            c,
            radius: math.min(corner, 6),
          ).copyWith(edge: glossSocketBorderColor(c)),
    child: on
        ? GlossRoleIcon(LucideIcons.check, size: 14, color: c.onJade)
        : some
        ? Center(
            child: SizedBox(
              width: 9,
              height: 2,
              child: ColoredBox(color: c.onJade),
            ),
          )
        : null,
  ),
);

/// A table whose rows can be sorted, selected, filtered and paged. With
/// [detailBuilder] a row opens to show more.
///
/// ```dart
/// GlossDataTable<({String name, int minutes})>(controller: controller, cell: (recipe, column) => column == 'name' ? recipe.name : '${recipe.minutes} min')
/// ```
class GlossDataTable<R> extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A table over [controller].
  const GlossDataTable({
    super.key,
    required this.controller,
    this.cell,
    this.cellBuilder,
    this.detailBuilder,
    this.selectable = true,
    this.onActivate,
    this.emptyText,
    this.style,
  });

  /// The rows, columns and state.
  final GlossTableController<R> controller;

  /// A cell's text.
  final String Function(R row, String columnId)? cell;

  /// Builds a cell of your own, in place of its text.
  final Widget Function(BuildContext, R, String)? cellBuilder;

  /// What a row shows when it is opened, with the arrow at its start or the
  /// left and right arrow keys; null for a row that doesn't open.
  final Widget? Function(BuildContext context, R row)? detailBuilder;

  /// Whether rows can be selected.
  final bool selectable;

  /// Called with a row on Enter, or when it is pressed if rows can't be
  /// selected.
  final ValueChanged<R>? onActivate;

  /// The text for a table without rows; "No results" in the app's language when
  /// null.
  final String? emptyText;

  /// Its style, over [GlossThemeData.dataTableStyle].
  final GlossStyle? style;

  static const double _box = 48;
  static const double _opener = 32;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).dataTableStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final words = RawWidgetsLocalizations.of(context);
    final layers = [style, theme.dataTableStyle];
    final frame = RawStyleOf(layers, const {});
    // In large text words get half as much again as numbers, for the longest of
    // them to stay whole on a phone, and a number gives way a little.
    final large = MediaQuery.textScalerOf(context).scale(1) > 1.5;
    int flex(RawDataColumn<R> col) =>
        (col as GlossDataColumn<R>).flex *
        (!large
            ? 1
            : col.numeric
            ? 2
            : 3);
    final opens = detailBuilder != null;
    // The first column stands close to the chevron, whose own room keeps the two
    // apart.
    double startOf(RawDataColumn<R> column) =>
        opens && identical(column, controller.columns.first)
        ? GlossSpacing.tight
        : GlossSpacing.medium;
    // The chevron a press opens the row by; a row with nothing inside keeps its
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
              child: Center(
                child: GlossChevron(
                  open: row.isExpanded,
                  color: c.textSecondary,
                ),
              ),
            ),
          ),
        ),
      },
    );
    final table = RawDataTable<R>(
      controller: controller,
      selectable: selectable,
      onActivate: onActivate,
      detailBuilder: detailBuilder,
      motion: theme.motion.panel,
      // Under the row's words, on the floor of the table's well.
      detailRowBuilder: (context, row, detail, animation) => SizeTransition(
        sizeFactor: animation,
        alignment: Alignment.topCenter,
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start:
                GlossSpacing.tight +
                _opener +
                (selectable ? _box - GlossSpacing.tight : 0) +
                GlossSpacing.tight,
            end: GlossSpacing.regular,
            top: GlossSpacing.tight,
            bottom: GlossSpacing.regular,
          ),
          child: SizedBox(
            width: double.infinity,
            child: DefaultTextStyle.merge(
              style: t.secondary.copyWith(color: c.text),
              child: GlossGroundScope(ground: GlossGround.well, child: detail),
            ),
          ),
        ),
      ),
      headerBuilder: (context, column, sort, states) {
        final focused = states.contains(WidgetState.focused);
        return GlossGlazeHighlight(
          focused: focused,
          hovered: states.contains(WidgetState.hovered),
          pressed: states.contains(WidgetState.pressed),
          inside: true,
          radius: glossCorner(theme, RawCorner.small, 8),
          inset: 1,
          // A header sorts on a tap: a finger's height (the touch floor) on
          // every input, so the header row keeps one height.
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: RawTapTargets.of(context).touch.height,
            ),
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                startOf(column),
                GlossSpacing.small,
                GlossSpacing.medium,
                GlossSpacing.small,
              ),
              child: Row(
                mainAxisAlignment: column.numeric
                    ? MainAxisAlignment.end
                    : MainAxisAlignment.start,
                children: [
                  Flexible(
                    child: RawWholeLetters(
                      child: Text(
                        column.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: glossLetterpress(
                          t.caption.copyWith(
                            color: sort == null ? c.textSecondary : c.text,
                            fontWeight: FontWeight.w600,
                          ),
                          c,
                        ),
                      ),
                    ),
                  ),
                  // Only the column the rows are sorted by carries an arrow
                  // (as a desk's tables do): an arrow on every heading
                  // would take the room a narrow column's words need.
                  if (column.sortable && sort != null) ...[
                    const SizedBox(width: GlossSpacing.tight),
                    Icon(
                      switch (sort) {
                        RawSortDirection.ascending => LucideIcons.arrowUp,
                        RawSortDirection.descending => LucideIcons.arrowDown,
                      },
                      size: 14,
                      color: c.jadeText,
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
      headerRowBuilder: (context, cells) {
        final page = controller.pageSelection;
        // The headings stand in from the card's sides as the rows' plates
        // do, so each heading, and the select-all tick, stands over its
        // column.
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: GlossSpacing.tight),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (opens) const SizedBox(width: _opener),
                if (selectable)
                  RawButton(
                    onPressed: controller.pageRows.isEmpty
                        ? null
                        : controller.togglePage,
                    semanticLabel: words.selectedLabel,
                    // A checkbox, not a button, as Flutter's Checkbox reads.
                    role: RawButtonRole.checkbox,
                    checked: page == RawDataTableSelection.all,
                    builder: (context, states, _) => GlossGlazeHighlight(
                      focused: states.contains(WidgetState.focused),
                      hovered: states.contains(WidgetState.hovered),
                      pressed: states.contains(WidgetState.pressed),
                      inside: true,
                      radius: glossCorner(theme, RawCorner.small, 8),
                      inset: 1,
                      child: SizedBox(
                        width: _box - GlossSpacing.tight,
                        child: Center(
                          child: _tick(
                            c,
                            corner: glossCorner(theme, RawCorner.extraSmall, 6),
                            on: page == RawDataTableSelection.all,
                            some: page == RawDataTableSelection.some,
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
      cellBuilder: (context, row, column) {
        final content = glossContent(
          cellBuilder?.call(context, row, column.id) ??
              Text(cell?.call(row, column.id) ?? ''),
          textAlign: column.numeric ? TextAlign.end : TextAlign.start,
          style: t.body
              .copyWith(
                fontFeatures: column.numeric
                    ? const [FontFeature.tabularFigures()]
                    : null,
              )
              .merge(frame.textStyle),
        );
        return Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            startOf(column),
            GlossSpacing.medium,
            GlossSpacing.medium,
            GlossSpacing.medium,
          ),
          child: large && column.numeric
              ? FittedBox(fit: BoxFit.scaleDown, child: content)
              : content,
        );
      },
      rowBuilder: (context, row, cells) {
        final states = row.states;
        final pressed = states.contains(WidgetState.pressed);
        final keyed = states.contains(WidgetState.focused);
        final lit = states.contains(WidgetState.hovered);
        final layered = RawStyleOf(layers, {
          ...states,
          if (row.selected) WidgetState.selected,
        });
        var plate = pressed
            ? _pressedWell(c, glossCorner(theme, RawCorner.medium, 10))
            // The chosen row is the floor it lies on lit, a jade gel level
            // with it.
            : row.selected
            ? glossLitFloor(c, radius: glossCorner(theme, RawCorner.medium, 10))
            // Under the pointer the whole row glazes evenly; the keys' row
            // takes the same glaze, the gel's light glowing up from its foot.
            : glossRowGlaze(
                c,
                highlight: lit ? 1 : 0,
                keyed: keyed ? 1 : 0,
                radius: glossCorner(theme, RawCorner.medium, 10),
              );
        if (row.selected && layered.backgroundColor != null) {
          plate = plate.glazed(layered.backgroundColor!);
        }
        if (row.selected && keyed && !pressed) {
          plate = plate.copyWith(glow: glossKeyedGlow(c));
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const GlossDivider(
              indent: GlossSpacing.small,
              endIndent: GlossSpacing.small,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: GlossSpacing.tight,
                vertical: GlossMetrics.borderPadding,
              ),
              child: AnimatedGlossSurface(
                decoration: plate.copyWith(
                  foreground: layered.foregroundColor ?? c.text,
                ),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (opens) opener(row),
                      if (selectable)
                        ExcludeSemantics(
                          child: SizedBox(
                            width: _box - GlossSpacing.tight,
                            child: Center(
                              child: _tick(
                                c,
                                corner: glossCorner(
                                  theme,
                                  RawCorner.extraSmall,
                                  6,
                                ),
                                on: row.selected,
                              ),
                            ),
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
    // The rows sit in a well below the page (law 3), not on a raised card.
    var card = glossCutLike(
      context,
      GlossSurfaceDecoration.well(
        c,
        radius: glossCorner(theme, RawCorner.medium),
      ),
      frame,
    );
    if (frame.backgroundColor != null) {
      card = card.glazed(frame.backgroundColor!);
    }
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          GlossSurface(
            decoration: card,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: GlossSpacing.tight),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  table,
                  if (controller.pageRows.isEmpty) ...[
                    const GlossDivider(),
                    Padding(
                      padding: const EdgeInsets.all(GlossSpacing.regular),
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
            const SizedBox(height: GlossSpacing.medium),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: GlossSpacing.medium,
              runSpacing: GlossSpacing.small,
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
                GlossPagination(
                  page: controller.page,
                  pageCount: controller.pageCount,
                  onPageChanged: controller.goToPage,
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

/// A scroll view with Gloss's scroll bar, shown while it scrolls or the pointer
/// is near.
///
/// ```dart
/// GlossScrollArea(controller: scroll, child: Column(children: rows))
/// ```
class GlossScrollArea extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Scrolls [child] with [controller].
  const GlossScrollArea({
    super.key,
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.semanticLabel,
    this.style,
  });

  /// The scroll controller, which [child]'s scroll view uses too.
  final ScrollController controller;

  /// What scrolls.
  final Widget child;

  /// Which way it scrolls.
  final Axis axis;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [GlossThemeData.scrollAreaStyle].
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).scrollAreaStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.scrollAreaStyle];
    return RawScrollArea(
      controller: controller,
      axis: axis,
      semanticLabel: semanticLabel,
      thickness: 12,
      trackBuilder: (context, thumb) => AnimatedOpacity(
        opacity: thumb.visible ? 1 : 0,
        duration: const Duration(milliseconds: 160),
        child: Padding(
          padding: const EdgeInsets.all(GlossMetrics.borderPadding),
          child: GlossSurface(
            decoration: GlossSurfaceDecoration.well(c).copyWith(lift: -0.6),
          ),
        ),
      ),
      thumbBuilder: (context, thumb) {
        final held = thumb.states.contains(WidgetState.pressed);
        var bead = GlossSurfaceDecoration.pearl(c).copyWith(
          lift: held ? 0.4 : 0.8,
          travel: held ? 1 : 0,
          focus: glossGlazeOf(c, thumb.states),
        );
        final fill = RawStyleOf(layers, thumb.states).backgroundColor;
        if (fill != null) bead = bead.glazed(fill);
        return AnimatedOpacity(
          opacity: thumb.visible ? 1 : 0,
          duration: const Duration(milliseconds: 160),
          child: Padding(
            padding: const EdgeInsets.all(GlossMetrics.borderPadding),
            child: AnimatedGlossSurface(decoration: bead),
          ),
        );
      },
      frameBuilder: (context, states, area) => GlossGlazePointerBuilder(
        enabled: true,
        builder: (over, down) => GlossGlazeHighlight(
          focused: states.contains(WidgetState.focused),
          hovered: over,
          pressed: down,
          inside: true,
          radius: glossCorner(theme, RawCorner.small, 8),
          inset: 1,
          child: area,
        ),
      ),
      // Its well and bead are the view's one bar: the app's scroll
      // behaviour draws none of its own over it on a desktop.
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: child,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<Axis>('axis', axis));
  }
}

/// Two panes with a divider that can be dragged or moved with the arrow keys.
///
/// ```dart
/// GlossSplitView(first: RecipeList(), second: RecipeDetail())
/// ```
class GlossSplitView extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Two panes, side by side or one above the other.
  const GlossSplitView({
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

  /// The first pane: at the start, or on top.
  final Widget first;

  /// The second pane.
  final Widget second;

  /// Horizontal for side by side, vertical for one above the other.
  final Axis axis;

  /// The first pane's share at first.
  final double initialFraction;

  /// The least size of the first pane.
  final double minFirst;

  /// The least size of the second pane.
  final double minSecond;

  /// Called with the first pane's new share.
  final ValueChanged<double>? onChanged;

  /// The name of the divider for a screen reader; null uses one in the app's
  /// language.
  final String? semanticLabel;

  /// Its style, over [GlossThemeData.splitViewStyle].
  final GlossStyle? style;

  static const double _line = 2;
  static const double _reach = 16;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).splitViewStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.splitViewStyle];
    // Nothing a tap reaches sits under the handle's reach: each pane stands
    // clear of the line by what the reach adds to it.
    const clear = (_reach - _line) / 2;
    final across = axis == Axis.horizontal;
    return RawSplitView(
      first: Padding(
        padding: across
            ? const EdgeInsetsDirectional.only(end: clear)
            : const EdgeInsets.only(bottom: clear),
        child: first,
      ),
      second: Padding(
        padding: across
            ? const EdgeInsetsDirectional.only(start: clear)
            : const EdgeInsets.only(top: clear),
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
        final held = states.contains(WidgetState.pressed);
        var grip = GlossSurfaceDecoration.pearl(c)
            .copyWith(lift: held ? 0.5 : 1, focus: glossGlazeOf(c, states));
        if (layered.backgroundColor != null) {
          grip = grip.glazed(layered.backgroundColor!);
        }
        // A finger needs the bead to find the line; under a pointer the
        // line and the cursor say it, and the bead comes up only while the
        // pointer is over it, the keys hold it or it is held.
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
              child: along
                  ? const GlossDivider.vertical()
                  : const GlossDivider(),
            ),
            OverflowBox(
              maxWidth: along ? 10 : 40,
              maxHeight: along ? 40 : 10,
              child: AnimatedOpacity(
                opacity: shown ? 1 : 0,
                duration: const Duration(milliseconds: 120),
                child: SizedBox(
                  width: along ? 10 : 40,
                  height: along ? 40 : 10,
                  child: AnimatedGlossSurface(decoration: grip),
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

/// Slides turned by swiping, with the buttons at the sides or with the arrow
/// keys.
///
/// ```dart
/// GlossCarousel(itemCount: 3, itemBuilder: (context, i) => photos[i])
/// ```
class GlossCarousel extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.carouselStyle].
  final GlossStyle? style;

  /// A carousel of [itemCount] slides.
  const GlossCarousel({
    this.style,
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.aspectRatio = 16 / 9,
    this.semanticLabel,
    this.controller,
    this.onPageChanged,
  });

  /// How many slides.
  final int itemCount;

  /// Builds a slide.
  final IndexedWidgetBuilder itemBuilder;

  /// The width divided by the height.
  final double aspectRatio;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Turns the carousel from outside, as a [PageController] does a [PageView].
  /// Dispose it yourself.
  ///
  /// ```dart
  /// GlossCarousel(
  ///   controller: pager,
  ///   itemCount: 3,
  ///   itemBuilder: (context, index) => Text('Photo $index'),
  /// )
  /// ```
  final RawCarouselController? controller;

  /// Called with the index of the slide now shown.
  final ValueChanged<int>? onPageChanged;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).carouselStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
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
            child: GlossGlazePointerSurface(
              enabled: itemCount > 0,
              decoration: GlossSurfaceDecoration.well(
                c,
                radius: glossCorner(theme, RawCorner.large),
              ).copyWith(focus: glossFocusOf(c, focused: controls.focused)),
              child: Padding(
                padding: const EdgeInsets.all(GlossMetrics.frameBorderWidth),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(
                    glossCorner(theme, RawCorner.large) - 3,
                  ),
                  child: viewport,
                ),
              ),
            ),
          ),
          const SizedBox(height: GlossSpacing.medium),
          Row(
            children: [
              GlossIconButton(
                onPressed: controls.previous,
                tooltip: words.previousPageTooltip,
                icon: GlossRoleIcon(
                  rtl ? LucideIcons.chevronRight : LucideIcons.chevronLeft,
                ),
              ),
              Expanded(
                child: Center(
                  child: GlossPageDots(
                    pageCount: controls.count,
                    page: controls.page,
                    onPageChanged: controls.goToPage,
                  ),
                ),
              ),
              GlossIconButton(
                onPressed: controls.next,
                tooltip: words.nextPageTooltip,
                icon: GlossRoleIcon(
                  rtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight,
                ),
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
      ..add(DoubleProperty('aspectRatio', aspectRatio));
  }
}

/// A list whose rows can be moved: by the handle at the start, a long press, or
/// a screen reader's actions.
///
/// ```dart
/// GlossReorderableList<String>(items: steps, labelOf: (s) => s, onReorder: (from, to) {}, itemBuilder: (context, s) => Text(s))
/// ```
class GlossReorderableList<T extends Object> extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.reorderableListStyle].
  final GlossStyle? style;

  /// A list of [items], in order.
  const GlossReorderableList({
    this.style,
    super.key,
    required this.items,
    required this.onReorder,
    required this.itemBuilder,
    required this.labelOf,
    this.shrinkWrap = true,
  });

  /// The items.
  final List<T> items;

  /// Called to move the item at `from` to `to`, counted after it is taken out.
  final void Function(int from, int to) onReorder;

  /// A row's body.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// An item's text, for a screen reader.
  final String Function(T item) labelOf;

  /// Whether it is as tall as its rows, as inside another scroll view.
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).reorderableListStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final rowHeight = theme.controlHeight + 8;
    return GlossSurface(
      decoration: GlossSurfaceDecoration.well(
        c,
        radius: glossCorner(theme, RawCorner.medium),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
          glossCorner(theme, RawCorner.medium),
        ),
        child: RawReorderableList<T>(
          items: items,
          onReorder: onReorder,
          labelOf: labelOf,
          shrinkWrap: shrinkWrap,
          proxyDecorator: (child, index, animation) => AnimatedBuilder(
            animation: animation,
            builder: (context, _) => Transform.scale(
              scale: 1 + 0.02 * animation.value,
              child: GlossSurface(
                decoration: GlossSurfaceDecoration.porcelain(
                  c,
                  radius: glossCorner(theme, RawCorner.medium, 14),
                ).copyWith(lift: 1),
                child: _LiftedRow(child: child),
              ),
            ),
          ),
          itemBuilder: (context, item, reorder) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (reorder.index > 0)
                const _RowLine(
                  child: GlossEngravedLine(indent: 48, endIndent: 2),
                ),
              DefaultTextStyle.merge(
                style: theme.textTheme.body.copyWith(color: c.text),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: rowHeight),
                  child: Row(
                    children: [
                      // The grip is the row's own Tab stop: the keys on it
                      // light the panel under it, as they do a plain key.
                      reorder.buildHandle(
                        (context, states, _) => MouseRegion(
                          cursor: SystemMouseCursors.grab,
                          child: SizedBox(
                            width: 48,
                            height: rowHeight,
                            child: Center(
                              child: GlossGlazeHighlight(
                                focused: states.contains(WidgetState.focused),
                                radius: glossCorner(theme, RawCorner.small),
                                inside: true,
                                tint: true,
                                child: SizedBox.square(
                                  dimension: 36,
                                  child: GlossRoleIcon(
                                    LucideIcons.gripVertical,
                                    size: 20,
                                    color: states.contains(WidgetState.focused)
                                        ? c.text
                                        : c.textSecondary,
                                    shadows: [
                                      Shadow(
                                        color: c.letterpress,
                                        offset: Offset(
                                          0,
                                          c.letterpressBelow ? 1 : -1,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(child: itemBuilder(context, item)),
                      const SizedBox(width: GlossSpacing.regular),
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

// The row that is lifted out of a [GlossReorderableList].
class _LiftedRow extends InheritedWidget {
  const _LiftedRow({required super.child});

  @override
  bool updateShouldNotify(_LiftedRow oldWidget) => false;
}

// The line above a row of a [GlossReorderableList]. It stays in the list as the row is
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

/// One action behind a [GlossSwipeRow].
@immutable
class GlossSwipeAction {
  /// An action [label] that calls [onPressed].
  const GlossSwipeAction({
    required this.label,
    this.semanticLabel,
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
  });

  /// Its text.
  final Widget label;

  /// The name for a screen reader, where the label isn't text.
  final String? semanticLabel;

  /// The name that is read aloud, and that typing finds.
  String get spokenLabel => semanticLabel ?? glossLabelText(label);

  /// What it does.
  final VoidCallback onPressed;

  /// An icon; an [Icon] takes the action's size and colour.
  final Widget? icon;

  /// Whether it destroys something, which makes it red.
  final bool isDestructiveAction;
}

/// A row with actions that swiping it uncovers. A full swipe runs the
/// outermost.
///
/// Nothing shows that a row slides, so give the same actions a menu too: a
/// [GlossMenu] at the row's end. With the keyboard, an arrow key uncovers the
/// actions and Escape closes them; a screen reader offers them as the row's
/// actions.
///
/// ```dart
/// GlossSwipeRow(endActions: [GlossSwipeAction(label: Text('Delete'), isDestructiveAction: true, onPressed: () {})], child: const GlossListTile(title: Text('Lemon risotto')))
/// ```
class GlossSwipeRow extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.swipeRowStyle].
  final GlossStyle? style;

  /// A row with actions behind it.
  const GlossSwipeRow({
    this.style,
    super.key,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
  });

  /// The row.
  final Widget child;

  /// The actions behind its start.
  final List<GlossSwipeAction> startActions;

  /// The actions behind its end.
  final List<GlossSwipeAction> endActions;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).swipeRowStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    RawSwipeAction wrap(GlossSwipeAction a) => RawSwipeAction(
      label: a.spokenLabel,
      labelWidget: a.label,
      onPressed: a.onPressed,
      isDestructiveAction: a.isDestructiveAction,
      data: a,
    );
    // The key a row's action is: the danger key's ruby gel (jade for one
    // that keeps), its glaze, its rim and its lens, raised in the strip the
    // row uncovers. It stands 4 in from the strip's edges with its corners
    // concentric with the well's, as a row's plate does, so where it meets
    // the well's corners it follows them.
    final corner = math.max(
      0.0,
      glossCorner(theme, RawCorner.medium) - _keyInset,
    );
    // ui_core cuts a slid row at its own start and end, but a Gloss row runs
    // over its well's wall to the well's edge: it is cut where the wall
    // begins, so its words never run onto the wall. Nothing a row paints at
    // rest stands in the wall but the shade a press puts on its floor.
    return ClipRect(
      clipper: const _InsideTheWall(),
      child: RawSwipeActions(
        motion: RawMotion.spring(
          dampingRatio: GlossTheme.of(context).motion.panelSpring.dampingRatio,
          stiffness: GlossTheme.of(context).motion.panelSpring.stiffness,
        ),
        startActions: [for (final a in startActions) wrap(a)],
        endActions: [for (final a in endActions) wrap(a)],
        actionExtent: 88,
        actionBuilder: (context, action, details) {
          final a = action.data! as GlossSwipeAction;
          final pressed = details.states.contains(WidgetState.pressed);
          final face =
              (a.isDestructiveAction
                      ? GlossSurfaceDecoration.ruby(c)
                      : GlossSurfaceDecoration.gel(c))
                  .copyWith(
                    radius: corner,
                    // A full swipe that will run it brightens its lens.
                    lens: details.armed ? 0.9 : null,
                    travel: pressed ? 1 : 0,
                    focus: glossGlazeOf(c, details.states),
                  );
          // Its words show once the key has room for them, never cut at its
          // sides while the strip opens.
          final shown = ((details.reveal - 0.6) / 0.35).clamp(0.0, 1.0);
          final ink = face.foreground.withValues(
            alpha: face.foreground.a * shown,
          );
          return Padding(
            padding: const EdgeInsets.all(_keyInset),
            child: AnimatedGlossSurface(
              decoration: face,
              // Its words stay on the key while the strip opens round them.
              child: ClipRect(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (a.icon != null)
                        IconTheme.merge(
                          data: IconThemeData(
                            size: MediaQuery.textScalerOf(context).scale(20),
                            color: ink,
                          ),
                          child: a.icon!,
                        ),
                      glossContent(
                        a.label,
                        maxLines: 1,
                        style: theme.textTheme.caption.copyWith(
                          color: ink,
                          fontWeight: FontWeight.w600,
                          // Pressed into the gel, as a gel key's words are.
                          shadows: [
                            Shadow(
                              color: face.edge.withValues(alpha: 0.45 * shown),
                              offset: const Offset(0, -1),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
        // The row brings no floor of its own: the actions only ever fill
        // the strip it uncovers, so the well it sits in shows through. Off its
        // rest the row and the strip are cut at their start and end only, so
        // a key's shadow falls below it as every key's does.
        child: child,
      ),
    );
  }

  // How far the key stands in from its strip's edges: a row's plate's inset.
  static const double _keyInset = 4;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('startActions', startActions.length))
      ..add(IntProperty('endActions', endActions.length));
  }
}

// How thick a well's wall is, inside its edge: where GlossWell's engraved
// lines stop (lists.dart), and where a slid row is cut.
const double _wellWall = 2;

// A swipe row's cut: inside its well's wall at its start and end, open above
// and below by its own height, past any shadow a key casts.
class _InsideTheWall extends CustomClipper<Rect> {
  const _InsideTheWall();

  @override
  Rect getClip(Size size) => Rect.fromLTRB(
    _wellWall,
    -size.height,
    size.width - _wellWall,
    size.height * 2,
  );

  @override
  bool shouldReclip(_InsideTheWall oldClipper) => false;
}

/// Refreshes a list when it is pulled down at its top, with a spinner until
/// [onRefresh] completes.
///
/// ```dart
/// GlossPullToRefresh(onRefresh: sync, child: ListView(children: rows))
/// ```
class GlossPullToRefresh extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.pullToRefreshStyle].
  final GlossStyle? style;

  /// Pull to refresh for [child], a scroll view.
  const GlossPullToRefresh({
    this.style,
    super.key,
    required this.onRefresh,
    required this.child,
  });

  /// Refreshes; the spinner shows until it completes.
  final Future<void> Function() onRefresh;

  /// The scroll view.
  final Widget child;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).pullToRefreshStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final c = GlossTheme.of(context).colors;
    return RawRefreshIndicator(
      onRefresh: onRefresh,
      indicatorBuilder: (context, details) {
        final armed = details.mode == RawRefreshIndicatorMode.armed;
        final done = details.mode == RawRefreshIndicatorMode.done;
        final turning = details.mode == RawRefreshIndicatorMode.refresh;
        final face = armed || done
            ? GlossSurfaceDecoration.gel(c).copyWith(foreground: c.onJade)
            : GlossSurfaceDecoration.pearl(c)
                  .copyWith(foreground: c.textSecondary);
        return SizedBox(
          height: details.extent,
          child: ClipRect(
            // It grows with the pull, whole: in less than its height it would be
            // pressed flat.
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.all(GlossSpacing.small),
                  child: SizedBox.square(
                    dimension: 40,
                    child: turning
                        ? GlossSurface(
                            decoration: GlossSurfaceDecoration.pearl(c),
                            child: const Center(child: GlossSpinner(size: 24)),
                          )
                        : AnimatedGlossSurface(
                            decoration: face,
                            child: Center(
                              child: Transform.rotate(
                                angle: done
                                    ? 0
                                    : 3.14159 *
                                          details.progress.clamp(0.0, 1.0),
                                child: Icon(
                                  done
                                      ? LucideIcons.check
                                      : LucideIcons.arrowDown,
                                  size: 20,
                                  color: face.foreground,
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

/// The nodes of a [GlossTree] and which are open and selected. Create it in a
/// State and dispose it there.
class GlossTreeController<T extends Object> extends RawTreeController<T> {
  /// A controller with [roots], whose children [childrenOf] gives.
  GlossTreeController({
    required super.roots,
    required super.childrenOf,
    super.expanded,
  });
}

/// Rows inside rows, which open and close. The arrow keys move through them:
/// right opens, left closes.
///
/// ```dart
/// GlossTree<String>(controller: controller, labelOf: (folder) => folder)
/// ```
class GlossTree<T extends Object> extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A tree over [controller].
  const GlossTree({
    super.key,
    required this.controller,
    required this.labelOf,
    this.iconOf,
    this.itemBuilder,
    this.onActivate,
    this.semanticLabel,
    this.style,
  });

  /// Its nodes and state.
  final GlossTreeController<T> controller;

  /// A node's text.
  final String Function(T node) labelOf;

  /// A label of your own for a node.
  final Widget Function(BuildContext, T)? itemBuilder;

  /// A node's icon; an [Icon] takes the row's size and colour.
  final Widget? Function(T node)? iconOf;

  /// Called when a node is opened with Enter or a press.
  final ValueChanged<T>? onActivate;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [GlossThemeData.treeStyle].
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).treeStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.treeStyle];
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
        final pressed = states.contains(WidgetState.pressed);
        final keyed = states.contains(WidgetState.focused);
        final lit = states.contains(WidgetState.hovered);
        var plate = pressed
            ? _pressedWell(c, glossCorner(theme, RawCorner.medium, 10))
            // The chosen item is the floor it lies on lit, a jade gel level
            // with it.
            : item.selected
            ? glossLitFloor(
                c,
                radius: glossCorner(theme, RawCorner.medium, 10),
              ).copyWith(foreground: c.jadeText)
            // Under the pointer the whole row glazes evenly; the keys' row
            // takes the same glaze, the gel's light glowing up from its foot.
            : glossRowGlaze(
                c,
                highlight: lit ? 1 : 0,
                keyed: keyed ? 1 : 0,
                radius: glossCorner(theme, RawCorner.medium, 10),
              );
        if (item.selected && layered.backgroundColor != null) {
          plate = plate.glazed(layered.backgroundColor!);
        }
        if (item.selected && keyed && !pressed) {
          plate = plate.copyWith(glow: glossKeyedGlow(c));
        }
        // An app's corners for the rows' plates.
        plate = plate.copyWith(
          shape: glossMould(layered, theme),
          side: layered.side,
          depth: layered.depth,
          shadows: layered.shadows,
          corners: glossCornersOf(
            theme,
            layered,
            RawCorner.medium,
            Directionality.of(context),
          ),
        );
        final ink =
            layered.foregroundColor ?? (item.selected ? c.jadeText : c.text);
        final icon = iconOf?.call(item.row.node);
        // A row is 40 at least (its disclosure a 40 square), grows with
        // its words at a large text size, and follows a roomier density.
        final words = theme.textTheme.body;
        final line =
            MediaQuery.textScalerOf(context).scale(words.fontSize ?? 15) *
            (words.height ?? 1.6);
        return SizedBox(
          height: math.max(
            theme.controlHeight - 4,
            math.max(40.0, line + GlossSpacing.small * 2),
          ),
          child: Row(
            children: [
              for (var d = 0; d < item.row.depth; d++)
                SizedBox(
                  width: 22,
                  child: Center(
                    child: SizedBox(
                      width: 2,
                      height: double.infinity,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: ColoredBox(color: c.hairline)),
                          Expanded(
                            child: ColoredBox(
                              color: c.lip.withValues(alpha: c.lip.a * 0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: AnimatedGlossSurface(
                  decoration: plate.copyWith(foreground: ink),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 40,
                        child: item.hasChildren
                            ? MouseRegion(
                                cursor: SystemMouseCursors.click,
                                child: GestureDetector(
                                  onTap: item.toggle,
                                  behavior: HitTestBehavior.opaque,
                                  // Closed, it points along the line (to
                                  // the end side); open, down at what it
                                  // holds.
                                  child: Center(
                                    child: AnimatedRotation(
                                      turns: item.expanded
                                          ? 0
                                          : Directionality.of(context) ==
                                                TextDirection.rtl
                                          ? 0.25
                                          : -0.25,
                                      duration: rawReduceMotionOf(context)
                                          ? Duration.zero
                                          : const Duration(milliseconds: 180),
                                      curve: Curves.easeOutCubic,
                                      child: GlossChevron(
                                        open: false,
                                        color: c.textSecondary,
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
                            size: MediaQuery.textScalerOf(context).scale(18),
                            color: ink,
                          ),
                          child: icon,
                        ),
                        const SizedBox(width: GlossSpacing.small),
                      ],
                      Expanded(
                        child: glossContent(
                          itemBuilder?.call(context, item.row.node) ??
                              Text(labelOf(item.row.node)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.body
                              .copyWith(
                                color: ink,
                                fontWeight: item.selected
                                    ? FontWeight.w600
                                    : null,
                              )
                              .merge(layered.textStyle),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('semanticLabel', semanticLabel));
  }
}

// A row pressed in: a shallow well under the finger. In dark mode a well darker
// than the dark glass round it hardly shows, so it is glazed lighter, as the
// glaze under a pointer is, keeping the well's rim and shade.
GlossSurfaceDecoration _pressedWell(GlossColors c, double radius) {
  final well = GlossSurfaceDecoration.well(
    c,
    radius: radius,
  ).copyWith(lift: -0.6);
  return c.brightness == Brightness.light
      ? well
      : well.glazed(Color.lerp(c.well, c.text, 0.14)!);
}
