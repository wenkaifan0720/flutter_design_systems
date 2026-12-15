/// Lacquer's collections: a data table on a lacquer card, a scroll area with
/// a brass thumb, a split view, a carousel in a stringed frame, a list put
/// in order by hand, a row with actions under it, pull to refresh and a
/// tree.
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
import 'states.dart';
import 'words_fit.dart';
import 'theme.dart';
import 'wide_focus.dart';
import 'wayfinding.dart' show LacquerPageDots, LacquerPagination;

/// A row's plate in a lacquer list: bare at rest, a faint polish under the
/// pointer, the chosen one a step apart ([LacquerColors.chosen]), keyboard
/// focus as the brass end lines.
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

/// A lacquer card with no ornament: the quiet frame a table or a list
/// stands in.
Widget _quietCard(
  LacquerThemeData theme,
  Widget child, {
  BorderSide? side,
  RawCorners? corners,
  OutlinedBorder? shape,
  BorderRadiusGeometry? borderRadius,
}) => DecoratedBox(
  decoration: ShapeDecoration(
    color: theme.colors.surface,
    shape: lacquerShape(
      theme,
      RawCorner.medium,
      side: BorderSide(color: theme.colors.line, width: theme.stroke),
      styleSide: side,
      corners: corners,
      shape: shape,
      borderRadius: borderRadius,
    ),
  ),
  child: ClipPath(
    clipper: ShapeBorderClipper(
      shape: lacquerShape(
        theme,
        RawCorner.medium,
        corners: corners,
        shape: shape,
        borderRadius: borderRadius,
      ),
    ),
    child: child,
  ),
);

Widget _hairline(LacquerThemeData theme, {double indent = 0}) => Padding(
  padding: EdgeInsetsDirectional.only(start: indent),
  child: SizedBox(
    height: theme.stroke,
    child: ColoredBox(color: theme.colors.line),
  ),
);

/// A column of a [LacquerDataTable]: its share of the width in [flex].
class LacquerDataColumn<R> extends RawDataColumn<R> {
  /// A column [id] headed [label].
  const LacquerDataColumn({
    required super.id,
    required super.label,
    super.sortKey,
    super.numeric,
    this.flex = 1,
  });

  /// Its share of the table's width.
  final int flex;
}

/// The rows, sort, filter, page and selection of a [LacquerDataTable]; the
/// caller makes it and disposes it.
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

/// A data table on a quiet lacquer card: headings in tracked capitals that
/// sort on a tap (the sorted one in the text colour with its arrow in brass), rows
/// between hairlines that polish under the pointer and stand a step apart
/// when chosen, and pages under it when there are many. Narrower than its
/// text needs (large text on a phone), it scrolls sideways rather than cut
/// a heading or break a word.
///
/// ```dart
/// LacquerDataTable<({String title, int pages})>(
///   controller: controller,
///   cellBuilder: (context, book, column) =>
///       Text(column == 'title' ? book.title : '${book.pages}'),
/// )
/// ```
class LacquerDataTable<R> extends StatelessWidget {
  /// A table over [controller]'s rows.
  const LacquerDataTable({
    super.key,
    required this.controller,
    required this.cellBuilder,
    this.selectable = true,
    this.onActivate,
    this.empty,
    this.style,
  });

  /// The rows and their state.
  final LacquerTableController<R> controller;

  /// A cell: the row and the column's id. A [Text] is set in the table's
  /// text (and measured for the columns' widths); any other widget is laid
  /// out as given.
  ///
  /// ```dart
  /// LacquerDataTable<String>(controller: table, cellBuilder: (context, title, column) => Text(column == 'title' ? title : '${title.length}'))
  /// ```
  final Widget Function(BuildContext context, R row, String columnId)
  cellBuilder;

  /// Whether rows can be chosen.
  final bool selectable;

  /// A row opened (Enter, or a double tap).
  final ValueChanged<R>? onActivate;

  /// What it shows when no row matches; null: "No results".
  final Widget? empty;

  /// Overrides, over [LacquerThemeData.dataTableStyle] and then
  /// [LacquerThemeData.tableStyle]: `foreground` the cells' text, `textStyle`
  /// over their typeface, `padding` round each cell and `iconColor` the sorted
  /// column's arrow.
  ///
  /// Also `shape`, `borderRadius` or `corners` its outline, the lines inside it
  /// concentric; `side` its border; and `fixedSize`, `minimumSize` or
  /// `maximumSize` its size.
  ///
  /// Reads only `foreground`, `iconColor`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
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
    final table = RawDataTable<R>(
      controller: controller,
      selectable: selectable,
      onActivate: onActivate,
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
                  builder: (context, states, _) => LacquerStateSprings(
                    states: states,
                    builder: (context, v, _) => CustomPaint(
                      painter: LacquerPlatePainter(
                        _rowPlate(theme, v, 0),
                        Directionality.of(context),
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
                ),
              for (final (i, cellWidget) in cells.indexed)
                Expanded(flex: flex(controller.columns[i]), child: cellWidget),
            ],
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
                        final least = _least(context, headStyle, cellStyle);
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
    properties.add(
      FlagProperty('selectable', value: selectable, ifTrue: 'selectable'),
    );
  }
}

/// A scroll area: its own scroll bar, a slim brass thumb on a hairline
/// track, shown while it scrolls or the pointer is near; it takes the keys
/// (arrows, Page Up and Down) once focused, the brass end lines showing
/// then.
///
/// ```dart
/// LacquerScrollArea(
///   controller: controller,
///   child: ListView(controller: controller, children: const [Text('Notes')]),
/// )
/// ```
class LacquerScrollArea extends StatelessWidget {
  /// A scroll area over [child], driven by [controller].
  const LacquerScrollArea({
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

  /// Overrides: `fill` the brass thumb at its states (hovered, pressed), `edge`
  /// the track's hairline.
  ///
  /// Also `shape`, `borderRadius` or `corners` its outline, the lines inside it
  /// concentric; `side` its border; `padding` the space inside it; and `fixedSize`,
  /// `minimumSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize` and `fixedSize`.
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

/// Two panes and a hairline between them that a drag, or the arrows once
/// focused, moves; a brass grip rises on the line under the pointer, the
/// keys or a finger.
///
/// ```dart
/// LacquerSplitView(first: const Text('Shelves'), second: const Text('Poetry'))
/// ```
class LacquerSplitView extends StatelessWidget {
  /// [first] and [second] side by side (or one over the other).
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

  /// What a screen reader calls the line; null: "Resize".
  final String? semanticLabel;

  /// Overrides: `edge` the hairline between the panes, `fill` the brass grip at
  /// its states (hovered, focused, pressed).
  ///
  /// Also `shape`, `borderRadius` or `corners` its outline, the lines inside it
  /// concentric; `side` its border; `padding` the space inside it; and `fixedSize`,
  /// `minimumSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize` and `fixedSize`.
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

/// A carousel: slides in a frame strung with brass, turned by a swipe, the
/// keys beside the dots under it, or the arrows once focused.
///
/// ```dart
/// LacquerCarousel(
///   itemCount: 3,
///   itemBuilder: (context, i) => Center(child: Text('LacquerPlate ${i + 1}')),
/// )
/// ```
class LacquerCarousel extends StatelessWidget {
  /// A carousel of [itemCount] slides.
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

  /// How many slides.
  final int itemCount;

  /// Builds a slide.
  final IndexedWidgetBuilder itemBuilder;

  /// The frame's shape.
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
  /// LacquerCarousel(
  ///   controller: pager,
  ///   itemCount: 3,
  ///   itemBuilder: (context, index) => Text('Photo $index'),
  /// )
  /// ```
  final RawCarouselController? controller;

  /// A slide turned to.
  final ValueChanged<int>? onPageChanged;

  /// Overrides for its frame: `side` the brass string, `shape` (as given),
  /// `borderRadius` or `corners` its outline and `fill` the background behind a
  /// slide.
  ///
  /// Also `fixedSize`, `minimumSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize` and `fixedSize`.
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

/// A list put in order by hand: rows on a quiet lacquer card, each with a
/// grip at its start; a drag lifts a row off the card and sets it down
/// elsewhere, and the keys move it up or down (said as it moves).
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

  /// Overrides: `foreground` and `textStyle` the rows' text, `iconColor` the
  /// grips; for the row a drag holds, `fill` its panel, `side` its border and
  /// `shadows` its lift (at full lift).
  ///
  /// Also `shape`, `borderRadius` or `corners` its outline, the lines inside it
  /// concentric; `padding` the space inside it; `iconSize` its glyphs; `depth`
  /// its shadow (1 the design, 0 none); and `fixedSize`, `minimumSize` or
  /// `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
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
              decoration: ShapeDecoration(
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
              child: child,
            ),
          ),
          itemBuilder: (context, item, reorder) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (reorder.index > 0) _hairline(theme, indent: 48),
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

/// One action under a [LacquerSwipeRow].
@immutable
class LacquerSwipeAction {
  /// An action named [label] that does [onPressed].
  const LacquerSwipeAction({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
  });

  /// Its text.
  final Widget label;

  /// What it does.
  final VoidCallback onPressed;

  /// Its glyph, over the text.
  final Widget? icon;

  /// Whether it destroys something: a plate in the danger red.
  final bool isDestructiveAction;

  @override
  String toString() => 'LacquerSwipeAction($label)';
}

/// A row with actions under it: a swipe slides the row aside and shows
/// them as lacquer plates (the danger red for one that destroys); a long
/// swipe takes the last; a scroll of the list closes it.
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
  /// [child] with [startActions] and [endActions] under it.
  const LacquerSwipeRow({
    super.key,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
    this.style,
  });

  /// The row.
  final Widget child;

  /// The actions a swipe toward the end shows.
  final List<LacquerSwipeAction> startActions;

  /// The actions a swipe toward the start shows.
  final List<LacquerSwipeAction> endActions;

  /// Overrides for each action's plate at its states: `fill` and `foreground`
  /// (an action that is not destructive; a destructive one keeps the danger
  /// red), `edge` the border, `shape`, `borderRadius` or `corners` the outline and
  /// `textStyle` over the text's typeface.
  ///
  /// Also `padding` the space inside it; and `iconSize` its glyphs.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `textStyle` and `iconSize`.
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

/// Pull to refresh: pulled past its mark a raised lacquer disc turns its
/// arrow and takes a brass border; let go, the brass ticks turn until
/// [onRefresh] ends, then a brass check shows.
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

  /// Fetches again.
  final Future<void> Function() onRefresh;

  /// The scrolling content.
  final Widget child;

  /// Overrides for the disc that comes down: `fill` its lacquer, `edge` its border
  /// once armed, `iconColor` the glyph once armed.
  ///
  /// Also `shape`, `borderRadius` or `corners` its outline, the lines inside it
  /// concentric; `side` its border; `iconSize` its glyphs; and `fixedSize`,
  /// `minimumSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `iconColor`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize` and `iconSize`.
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
            child: Center(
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
                                : math.pi * details.progress.clamp(0.0, 1.0),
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
        );
      },
      child: child,
    );
  }
}

/// The nodes of a [LacquerTree], which open, and which is chosen; the
/// caller makes it and disposes it.
class LacquerTreeController<T extends Object> extends RawTreeController<T> {
  /// A controller over [roots], each node's children by [childrenOf].
  LacquerTreeController({
    required super.roots,
    required super.childrenOf,
    super.expanded,
  });
}

/// A tree: nested rows with hairlines down their depth, a chevron that
/// opens a node, the chosen row a step apart. The arrows walk it; Right and
/// Left open and close a node.
///
/// ```dart
/// LacquerTree<String>(controller: controller, labelOf: (node) => node)
/// ```
class LacquerTree<T extends Object> extends StatelessWidget {
  /// A tree over [controller]'s nodes.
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

  /// The nodes and their state.
  final LacquerTreeController<T> controller;

  /// A node's text: what a screen reader says and typing a letter finds;
  /// drawn as the row's [Text] unless [labelBuilder] gives one.
  final String Function(T node) labelOf;

  /// A node's own widget in its row, in the row's text; null: [labelOf]'s
  /// text.
  ///
  /// ```dart
  /// LacquerTree<String>(controller: shelves, labelOf: (shelf) => shelf, labelBuilder: (context, shelf) => Text.rich(TextSpan(text: shelf)))
  /// ```
  final Widget Function(BuildContext context, T node)? labelBuilder;

  /// A node's glyph.
  final Widget? Function(T node)? iconOf;

  /// A node opened (Enter, or a tap on a leaf).
  final ValueChanged<T>? onActivate;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Overrides, over [LacquerThemeData.treeStyle], at each row's states
  /// (selected when chosen): `foreground` the text and the glyph, `textStyle`
  /// over the text's typeface, `iconColor` the chevron and `edge` the depth's
  /// hairlines.
  ///
  /// Also `iconSize` its glyphs; and `fixedSize`, `minimumSize` or
  /// `maximumSize` its size.
  ///
  /// Reads only `foreground`, `iconColor`, `edge`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle` and `iconSize`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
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
