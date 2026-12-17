import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../material/resting.dart';
import '../material/item.dart';
import '../material/moulding.dart';
import '../material/selection.dart';
import '../material/relief.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'inputs.dart';
import 'kit.dart';
import '../material/merge.dart';

/// A row's ground in a list the keyboard and the pointer move through (a
/// table's row, a tree's node), or a heading that sorts: a piece of the
/// plastic of its own ([MouldedItem]), loaded under the pointer, tinted for
/// the keyboard, printed while chosen.
class _RowGround extends StatelessWidget {
  const _RowGround({
    required this.states,
    required this.selected,
    required this.child,
    this.isKey = false,
  });

  final Set<WidgetState> states;

  /// Whether it is a small key (a heading that sorts) round its words,
  /// rather than a row across the list.
  final bool isKey;

  /// Whether the row is chosen: printed in the key ink, as every chosen
  /// item is.
  final bool selected;
  final Widget child;

  @override
  Widget build(BuildContext context) => MouldedItem(
    states: states,
    selected: selected,
    radius: 8,
    inset: isKey ? 0 : 1,
    // A heading's key is smaller than its cell: the mouse anywhere in the
    // cell loads it.
    hovered: isKey && hoveredIn(states),
    child: child,
  );
}

/// The least a column keeps for each share of the width it takes: five
/// ems of body text.
double _columnFloor(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(14) * 5;

/// A column of a [PolariscopeTable]: its heading, its share of the width,
/// and whether its figures line up at the end.
@immutable
class PolariscopeTableColumn {
  /// A column headed [label].
  const PolariscopeTableColumn(
    this.label, {
    this.flex = 1,
    this.numeric = false,
  });

  /// The heading.
  final String label;

  /// Its share of the table's width.
  final int flex;

  /// Whether its cells line up at the end, as figures do.
  final bool numeric;
}

/// A table of [rows] under [columns]' headings, ruled between rows. A screen
/// reader moves through it by row and by cell.
///
/// For sorting, choosing rows and pages, see [PolariscopeDataTable].
///
/// {@category Data}
class PolariscopeTable extends StatelessWidget {
  /// A table of [rows], one widget a cell.
  const PolariscopeTable({
    super.key,
    required this.columns,
    required this.rows,
    this.striped = false,
    this.semanticLabel,
  });

  /// The columns.
  final List<PolariscopeTableColumn> columns;

  /// The rows, a widget for each column.
  final List<List<Widget>> rows;

  /// Whether every other row is tinted.
  final bool striped;

  /// What a screen reader calls the table.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    Widget cell(int i, Widget child, {required bool header}) => Expanded(
      flex: columns[i].flex,
      child: Semantics(
        role: header ? SemanticsRole.columnHeader : SemanticsRole.cell,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Align(
            alignment: columns[i].numeric
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            // Plain words keep a halo of the plastic, readable under a
            // touch on the plate the table sits on.
            child: relieved(
              child,
              header
                  ? theme.textTheme.caption.copyWith(color: c.inkSoft)
                  : theme.textTheme.body.copyWith(
                      color: c.ink,
                      fontFeatures: columns[i].numeric
                          ? const [FontFeature.tabularFigures()]
                          : null,
                    ),
              textAlign: columns[i].numeric ? TextAlign.end : TextAlign.start,
            ),
          ),
        ),
      ),
    );
    return AtLeastWide(
      minWidth:
          columns.fold<int>(0, (n, c) => n + c.flex) * _columnFloor(context),
      child: Semantics(
        role: SemanticsRole.table,
        label: semanticLabel,
        explicitChildNodes: true,
        child: Calm(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                role: SemanticsRole.row,
                explicitChildNodes: true,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: c.inkSoft.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      for (final (i, col) in columns.indexed)
                        cell(i, Text(col.label), header: true),
                    ],
                  ),
                ),
              ),
              for (final (r, row) in rows.indexed)
                Semantics(
                  role: SemanticsRole.row,
                  explicitChildNodes: true,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: striped && r.isOdd
                          ? c.selection.withValues(alpha: c.selection.a * 0.8)
                          : null,
                      border: r < rows.length - 1
                          ? Border(bottom: BorderSide(color: c.rule))
                          : null,
                    ),
                    child: Row(
                      children: [
                        for (final (i, child) in row.indexed)
                          cell(i, child, header: false),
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
}

/// A [PolariscopeDataTable]'s column.
typedef PolariscopeDataColumn<R> = RawDataColumn<R>;

/// What a [PolariscopeDataTable] shows: its rows, sorting, filter, page and
/// the rows chosen.
typedef PolariscopeDataTableController<R> = RawDataTableController<R>;

/// A table over [controller]: headings that sort, rows the arrow keys move
/// through and Space chooses, a box to choose the whole page, and pages
/// (show [PolariscopePagination] beside it for those).
///
/// {@category Data}
class PolariscopeDataTable<R> extends StatelessWidget {
  /// A table of [controller]'s page, each cell from [cellBuilder].
  const PolariscopeDataTable({
    super.key,
    required this.controller,
    required this.cellBuilder,
    this.selectable = true,
    this.onActivate,
    this.flexOf,
    this.selectAllLabel = 'Select all',
  });

  /// The rows, columns, sorting, page and choice.
  final PolariscopeDataTableController<R> controller;

  /// A cell's content.
  final Widget Function(
    BuildContext context,
    R row,
    PolariscopeDataColumn<R> column,
  )
  cellBuilder;

  /// Whether rows can be chosen.
  final bool selectable;

  /// Called when a row is opened (Enter, or a double tap).
  final ValueChanged<R>? onActivate;

  /// A column's share of the width; 1 when null.
  final int Function(PolariscopeDataColumn<R> column)? flexOf;

  /// What a screen reader calls the box that chooses the page. Left at
  /// "Select all", another language hears ui_core's word for it
  /// ([RawWidgetsLocalizations.selectAllButtonLabel]).
  final String selectAllLabel;

  // [selectAllLabel], or ui_core's word outside English when left at the
  // default.
  String _selectAll(BuildContext context) =>
      selectAllLabel == 'Select all' &&
          (Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') != 'en'
      ? RawWidgetsLocalizations.of(context).selectAllButtonLabel
      : selectAllLabel;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    int flex(PolariscopeDataColumn<R> column) => flexOf?.call(column) ?? 1;
    Widget flexRow(List<Widget> cells) => Row(
      children: [
        for (final (i, column) in controller.columns.indexed)
          Expanded(flex: flex(column), child: cells[i]),
      ],
    );
    const boxRoom = EdgeInsetsDirectional.only(start: 6, end: 2);
    // Tab runs through the box and the headings, then the rows, in the
    // order they are built: reading order could take the rows first.
    // Each column keeps its share of the floor, and room for its heading
    // on one line.
    final floor = _columnFloor(context);
    double heading(PolariscopeDataColumn<R> column) {
      final painter = TextPainter(
        text: TextSpan(
          text: column.label,
          style: theme.textTheme.caption.copyWith(
            fontVariations: const [FontVariation.weight(640)],
          ),
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final w = painter.width;
      painter.dispose();
      return w + (column.sortable ? 20 : 0) + 26;
    }

    return AtLeastWide(
      // The least width at which the flex split still gives every column
      // its floor: the column that needs most for its share sets it.
      minWidth:
          controller.columns.fold<double>(0, (most, c) {
            final shares = controller.columns.fold<int>(
              0,
              (n, d) => n + flex(d),
            );
            return math.max(
              most,
              math.max(flex(c) * floor, heading(c)) * shares / flex(c),
            );
          }) +
          (selectable ? 40 : 0),
      child: FocusTraversalGroup(
        policy: WidgetOrderTraversalPolicy(),
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) => Calm(
            child: RawDataTable<R>(
              controller: controller,
              selectable: selectable,
              onActivate: onActivate,
              headerRowBuilder: (context, cells) => DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: c.inkSoft.withValues(alpha: 0.5)),
                  ),
                ),
                child: Row(
                  children: [
                    if (selectable)
                      Padding(
                        padding: boxRoom,
                        child: PolariscopeCheckbox(
                          value: switch (controller.pageSelection) {
                            RawDataTableSelection.all => true,
                            RawDataTableSelection.some => null,
                            RawDataTableSelection.none => false,
                          },
                          tristate: true,
                          semanticLabel: _selectAll(context),
                          onChanged: (_) => controller.togglePage(),
                        ),
                      ),
                    Expanded(child: flexRow(cells)),
                  ],
                ),
              ),
              headerBuilder: (context, column, sort, states) {
                // Hovered, pressed or focused, the heading's words take the full
                // ink: they sit on the key's tint then, not on the table.
                final lit =
                    states.contains(WidgetState.hovered) ||
                    pressedIn(states) ||
                    focusedIn(states);
                // A heading that sorts is a small key round its words, in line
                // with the cells' words under it.
                return Padding(
                  padding: const EdgeInsets.all(6),
                  child: Align(
                    alignment: column.numeric
                        ? AlignmentDirectional.centerEnd
                        : AlignmentDirectional.centerStart,
                    child: _RowGround(
                      states: states,
                      selected: false,
                      isKey: true,
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child:
                                  column.labelWidget ??
                                  ReliefText(
                                    column.label,
                                    style: theme.textTheme.caption.copyWith(
                                      color: sort != null || lit
                                          ? c.ink
                                          : c.inkSoft,
                                      fontVariations: [
                                        FontVariation.weight(
                                          sort != null ? 640 : 560,
                                        ),
                                      ],
                                    ),
                                  ),
                            ),
                            if (column.sortable) ...[
                              const Gap(4),
                              IconTheme.merge(
                                data: IconThemeData(
                                  size: 16,
                                  color: sort == null && !lit
                                      ? c.inkFaint
                                      : c.ink,
                                ),
                                child: theme.glyphs.build(
                                  context,
                                  switch (sort) {
                                    RawSortDirection.ascending =>
                                      RawGlyph.sortAscending,
                                    RawSortDirection.descending =>
                                      RawGlyph.sortDescending,
                                    null => RawGlyph.sortable,
                                  },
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
              cellBuilder: (context, row, column) => Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                child: Align(
                  alignment: column.numeric
                      ? AlignmentDirectional.centerEnd
                      : AlignmentDirectional.centerStart,
                  // A cell's plain words keep a halo of the plastic (or of
                  // the print, on a chosen row): readable under a touch.
                  child: DefaultTextStyle.merge(
                    overflow: TextOverflow.ellipsis,
                    child: relieved(
                      cellBuilder(context, row, column),
                      theme.textTheme.body.copyWith(
                        color: controller.isSelected(row) ? c.onKey : c.ink,
                        fontFeatures: column.numeric
                            ? const [FontFeature.tabularFigures()]
                            : null,
                      ),
                      maxLines: 2,
                    ),
                  ),
                ),
              ),
              rowBuilder: (context, row, cells) {
                final last = row.index == controller.pageRows.length - 1;
                return DecoratedBox(
                  decoration: BoxDecoration(
                    border: last
                        ? null
                        : Border(bottom: BorderSide(color: c.rule)),
                  ),
                  // A chosen row is printed, as every chosen item is; its
                  // box says so too.
                  child: _RowGround(
                    states: row.states,
                    selected: row.selected,
                    child: Row(
                      children: [
                        if (selectable)
                          Padding(
                            padding: boxRoom,
                            // The row says it is chosen; its box is for the eye.
                            child: ExcludeFocus(
                              child: ExcludeSemantics(
                                child: IgnorePointer(
                                  child: PolariscopeCheckbox(
                                    value: row.selected,
                                    onChanged: (_) {},
                                  ),
                                ),
                              ),
                            ),
                          ),
                        Expanded(
                          child: row.selected
                              ? Relief(
                                  ground: c.key,
                                  printed: true,
                                  child: flexRow(cells),
                                )
                              : flexRow(cells),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Two panes with a divider between them that the pointer drags and the
/// arrow keys move once it has focus.
///
/// {@category Layout}
class PolariscopeSplitView extends StatelessWidget {
  /// [first] and [second] side by side, or one over the other for a
  /// vertical [axis].
  const PolariscopeSplitView({
    super.key,
    required this.first,
    required this.second,
    this.axis = Axis.horizontal,
    this.fraction,
    this.initialFraction = 0.5,
    this.onChanged,
    this.minFirst = 0,
    this.minSecond = 0,
    this.semanticLabel,
    this.merge,
  });

  /// The first pane: the start one, or the top one.
  final Widget first;

  /// The second pane.
  final Widget second;

  /// The way the panes lie.
  final Axis axis;

  /// The first pane's share, when the caller holds it.
  final double? fraction;

  /// The first pane's share to begin with.
  final double initialFraction;

  /// Called with each new share.
  final ValueChanged<double>? onChanged;

  /// The least the first pane keeps, in logical pixels.
  final double minFirst;

  /// The least the second pane keeps.
  final double minSecond;

  /// What a screen reader calls the divider.
  final String? semanticLabel;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
    final c = PolariscopeTheme.of(context).colors;
    return RawSplitView(
      first: first,
      second: second,
      axis: axis,
      fraction: fraction,
      initialFraction: initialFraction,
      onChanged: onChanged,
      minFirst: minFirst,
      minSecond: minSecond,
      semanticLabel: semanticLabel,
      dividerThickness: 12,
      hitExtent: 24,
      dividerBuilder: (context, states, axis) {
        final across = axis == Axis.horizontal;
        final held = pressedIn(states) || states.contains(WidgetState.dragged);
        return Stack(
          alignment: Alignment.center,
          children: [
            // The seam between the panes.
            if (across)
              Container(width: 1, color: c.rule)
            else
              Container(height: 1, color: c.rule),
            // The grip: a small key on the seam.
            SizedBox(
              width: across ? 10 : 40,
              height: across ? 40 : 10,
              child: Moulding(
                kind: PolariscopeSplitView,
                merge: merge,
                mould: Mould(ground: groundOf(context), radius: 5),
                pressed: held,
                focused: focusedIn(states),
                core: 8,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// A carousel's dots: one for each page, the current one printed long. Each
/// dot goes to its page when [onPageChanged] is given.
///
/// {@category Navigation}
class PolariscopePageDots extends StatefulWidget {
  /// Dots for [pageCount] pages, at [page].
  const PolariscopePageDots({
    super.key,
    required this.pageCount,
    required this.page,
    this.onPageChanged,
    this.pageLabel,
    this.merge,
  });

  /// How many pages.
  final int pageCount;

  /// The current page, from 0.
  final int page;

  /// Called with the page a dot goes to; null leaves the dots to show the
  /// page alone.
  final ValueChanged<int>? onPageChanged;

  /// What a screen reader calls a page's dot ('Slide 2 of 5' by default).
  final String Function(int index, int count)? pageLabel;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  State<PolariscopePageDots> createState() => _PageDotsState();
}

class _PageDotsState extends State<PolariscopePageDots>
    with KeyStates<PolariscopePageDots> {
  static const _dot = 8.0;
  static const _long = 22.0;
  static const _gap = 10.0;
  static const _h = 24.0;

  @override
  Widget build(BuildContext context) {
    final c = PolariscopeTheme.of(context).colors;
    final words = RawWidgetsLocalizations.of(context);
    trimKeys(widget.pageCount);
    String label(int i) =>
        widget.pageLabel?.call(i, widget.pageCount) ??
        words.carouselSlideLabel(i, widget.pageCount);
    final tap = widget.onPageChanged;
    // Each dot sits in a cell as wide as the gap round it, so a finger
    // finds it.
    double cellOf(int i) => (i == widget.page ? _long : _dot) + _gap;
    var x = 6.0;
    final cells = <Rect>[];
    for (var i = 0; i < widget.pageCount; i++) {
      final w = cellOf(i);
      cells.add(Rect.fromLTWH(x, 0, w, _h));
      x += w;
    }
    final width = x + 6;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    Rect place(Rect r) => rtl
        ? Rect.fromLTRB(width - r.right, r.top, width - r.left, r.bottom)
        : r;
    final focused = focusedKey;
    return Semantics(
      container: true,
      child: SizedBox(
        width: width,
        height: _h,
        child: Moulding(
          kind: PolariscopePageDots,
          merge: widget.merge,
          mould: Mould(
            ground: groundOf(context),
            radius: _h / 2,
            residual: 0.5,
          ),
          pressed: pressedKey != null,
          focused: focused != null,
          focusBox: focused == null ? null : place(cells[focused]).deflate(2),
          child: Stack(
            children: [
              for (var i = 0; i < widget.pageCount; i++)
                Positioned.fromRect(
                  rect: place(cells[i]),
                  child: tap == null
                      ? Semantics(
                          label: label(i),
                          selected: i == widget.page,
                          child: _DotFace(
                            current: i == widget.page,
                            color: i == widget.page ? c.key : c.inkFaint,
                          ),
                        )
                      : RawButton(
                          onPressed: () => tap(i),
                          semanticLabel: label(i),
                          semanticSelected: i == widget.page,
                          builder: (context, states, _) {
                            reportKey(i, states);
                            return _DotFace(
                              current: i == widget.page,
                              color: i == widget.page ? c.key : c.inkFaint,
                            );
                          },
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DotFace extends StatelessWidget {
  const _DotFace({required this.current, required this.color});

  final bool current;
  final Color color;

  @override
  Widget build(BuildContext context) => Center(
    child: AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 200),
      width: current ? _PageDotsState._long : _PageDotsState._dot,
      height: _PageDotsState._dot,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(_PageDotsState._dot / 2),
      ),
    ),
  );
}

/// What turns a [PolariscopeCarousel]'s slides from outside it.
typedef PolariscopeCarouselController = RawCarouselController;

/// Slides seen through one moulded frame, as in a slide viewer: they swipe
/// under its window, with a key either side and dots below; the arrow keys
/// turn them once it has focus.
///
/// Slides are pictures and words. The window's round corners cut them as
/// they pass, so a moulded part inside a slide is cut there too.
///
/// {@category Data}
class PolariscopeCarousel extends StatelessWidget {
  /// [itemCount] slides from [itemBuilder].
  const PolariscopeCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.controller,
    this.initialPage = 0,
    this.viewportFraction = 1,
    this.loop = false,
    this.autoplayInterval,
    this.onPageChanged,
    this.semanticLabel,
    this.showControls = true,
    this.height,
    this.merge,
  });

  /// How many slides.
  final int itemCount;

  /// A slide.
  final IndexedWidgetBuilder itemBuilder;

  /// Turns the slides from outside.
  final PolariscopeCarouselController? controller;

  /// The slide it opens on.
  final int initialPage;

  /// How much of the width a slide takes; under 1 the next one peeks in.
  final double viewportFraction;

  /// Whether the last slide leads on to the first.
  final bool loop;

  /// How often it turns by itself; null for never. It stops while it is
  /// hovered or focused, and under Reduce Motion.
  final Duration? autoplayInterval;

  /// Called with the slide it turns to.
  final ValueChanged<int>? onPageChanged;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Whether the keys and dots show under it.
  final bool showControls;

  /// The frame's height; null fills the height it is given, or takes 240
  /// where that is unbounded.
  final double? height;

  // The plastic round the window.
  static const _bezel = 8.0;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    return RawCarousel(
      itemCount: itemCount,
      itemBuilder: itemBuilder,
      controller: controller,
      initialPage: initialPage,
      viewportFraction: viewportFraction,
      loop: loop,
      autoplayInterval: autoplayInterval,
      onPageChanged: onPageChanged,
      semanticLabel: semanticLabel,
      slidePadding: EdgeInsets.symmetric(
        horizontal: viewportFraction < 1 ? _bezel / 2 : 0,
      ),
      // The frame's window cuts the slides, with its own round corners.
      clipBehavior: Clip.none,
      layoutBuilder: (context, viewport, controls) => LayoutBuilder(
        builder: (context, box) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height:
                  height ??
                  (box.hasBoundedHeight
                      ? math.max(0, box.maxHeight - (showControls ? 48 : 0))
                      : 240),
              child: _frame(context, viewport, focused: controls.focused),
            ),
            if (showControls) ...[
              const Gap(12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  PolariscopeIconButtonSmall(
                    onPressed: controls.previous,
                    semanticLabel: words.previousPageTooltip,
                    icon: PolariscopeIcons.chevronStart,
                  ),
                  const Gap(12),
                  PolariscopePageDots(
                    pageCount: controls.count,
                    page: controls.page,
                    onPageChanged: controls.goToPage,
                  ),
                  const Gap(12),
                  PolariscopeIconButtonSmall(
                    onPressed: controls.next,
                    semanticLabel: words.nextPageTooltip,
                    icon: PolariscopeIcons.chevronEnd,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _frame(
    BuildContext context,
    Widget viewport, {
    required bool focused,
  }) {
    final theme = PolariscopeTheme.of(context);
    final r = theme.shapes.plate;
    // A swipe loads the frame where the finger is, so pressed stays null.
    return Moulding(
      kind: PolariscopeCarousel,
      merge: merge,
      mould: Mould(ground: groundOf(context), radius: r),
      focused: focused,
      child: Padding(
        padding: const EdgeInsets.all(_bezel),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(math.max(0, r - _bezel)),
          child: viewport,
        ),
      ),
    );
  }
}

/// A small flat round key, as a carousel's turn keys.
@visibleForTesting
class PolariscopeIconButtonSmall extends StatelessWidget {
  /// A key showing [icon].
  const PolariscopeIconButtonSmall({
    super.key,
    required this.onPressed,
    required this.semanticLabel,
    required this.icon,
  });

  /// Called on a press; null disables it.
  final VoidCallback? onPressed;

  /// What a screen reader calls it.
  final String semanticLabel;

  /// Its glyph.
  final PolariscopeIconData icon;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    semanticLabel: semanticLabel,
    builder: (context, states, _) {
      final c = PolariscopeTheme.of(context).colors;
      final off = disabledIn(states);
      return SizedBox.square(
        dimension: 36,
        child: Moulding(
          mould: Mould(ground: groundOf(context), radius: 18, residual: 0.5),
          pressed: pressedIn(states),
          focused: focusedIn(states),
          enabled: !off,
          core: 8,
          child: Center(
            child: PolariscopeIcon(
              icon,
              size: 18,
              color: off ? c.inkFaint : c.ink,
              applyTextScaling: false,
            ),
          ),
        ),
      );
    },
  );
}

/// A list whose rows are dragged to a new place by their grips (or pressed
/// long anywhere, on touch), or moved with Alt and the arrow keys from the
/// grip. A screen reader hears each move.
///
/// {@category Data}
class PolariscopeReorderableList<T extends Object> extends StatelessWidget {
  /// [items] in order, each row from [itemBuilder] or its [labelOf].
  const PolariscopeReorderableList({
    super.key,
    required this.items,
    required this.onReorder,
    required this.labelOf,
    this.itemBuilder,
    this.keyOf,
    this.longPressToDrag = true,
    this.shrinkWrap = true,
    this.controller,
    this.merge,
  });

  /// The rows' items, in order.
  final List<T> items;

  /// Called to move the item at `from` to `to`.
  final void Function(int from, int to) onReorder;

  /// An item's words, for its row and for the screen reader.
  final String Function(T item) labelOf;

  /// A row's content; its [labelOf] in body text when null.
  final Widget Function(BuildContext context, T item)? itemBuilder;

  /// An item's lasting key; the item itself when null.
  final Object Function(T item)? keyOf;

  /// Whether a long press anywhere on a row picks it up.
  final bool longPressToDrag;

  /// Whether the list is as tall as its rows (true) or fills and scrolls.
  final bool shrinkWrap;

  /// Its scroll position.
  final ScrollController? controller;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    return RawReorderableList<T>(
      items: items,
      onReorder: onReorder,
      labelOf: labelOf,
      keyOf: keyOf,
      longPressToDrag: longPressToDrag,
      shrinkWrap: shrinkWrap,
      controller: controller,
      mouseCursor: WidgetStateMouseCursor.resolveWith(
        (states) => states.contains(WidgetState.dragged)
            ? SystemMouseCursors.grabbing
            : SystemMouseCursors.grab,
      ),
      // The row picked up is a plate lifted off the list, loaded where the
      // finger holds it.
      proxyDecorator: (child, index, animation) => Moulding(
        kind: PolariscopeReorderableList,
        merge: merge,
        mould: Mould(
          ground: c.raised,
          radius: theme.shapes.control,
          plate: true,
        ),
        followsPointer: true,
        child: child,
      ),
      // The rules between rows stop short of the edges, inside whatever
      // holds the list.
      itemBuilder: (context, item, reorder) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: reorder.index < reorder.count - 1
                ? Border(bottom: BorderSide(color: c.rule))
                : null,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 8),
              child: Row(
                children: [
                  Expanded(
                    child:
                        itemBuilder?.call(context, item) ??
                        Text(
                          labelOf(item),
                          style: theme.textTheme.body.copyWith(color: c.ink),
                        ),
                  ),
                  const Gap(8),
                  reorder.buildHandle(
                    (context, states, _) => SizedBox.square(
                      dimension: 36,
                      child: Moulding(
                        kind: PolariscopeReorderableList,
                        merge: merge,
                        mould: Mould(
                          ground: groundOf(context),
                          radius: 10,
                          residual: 0,
                        ),
                        pressed:
                            pressedIn(states) ||
                            states.contains(WidgetState.dragged),
                        focused: focusedIn(states),
                        core: 8,
                        child: Center(
                          child: PolariscopeIcon(
                            PolariscopeIcons.dragHandle,
                            size: 20,
                            applyTextScaling: false,
                            color: states.contains(WidgetState.hovered)
                                ? c.ink
                                : c.inkSoft,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A swipe action, as [PolariscopeSwipeActions] takes it.
typedef PolariscopeSwipeAction = RawSwipeAction;

/// Opens and closes a [PolariscopeSwipeActions] from outside it.
typedef PolariscopeSwipeActionsController = RawSwipeActionsController;

/// A row that slides aside to show actions behind it: from the end for
/// [endActions], from the start for [startActions]. A full swipe runs the
/// outermost; a screen reader finds the actions among the row's own.
///
/// {@category Data}
class PolariscopeSwipeActions extends StatelessWidget {
  /// [child] with [startActions] and [endActions] behind it.
  const PolariscopeSwipeActions({
    super.key,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
    this.fullSwipe = true,
    this.controller,
    this.onOpenChanged,
    this.merge,
  });

  /// The row.
  final Widget child;

  /// The actions a swipe towards the end shows, at the start.
  final List<PolariscopeSwipeAction> startActions;

  /// The actions a swipe towards the start shows, at the end.
  final List<PolariscopeSwipeAction> endActions;

  /// Whether a long swipe runs the outermost action.
  final bool fullSwipe;

  /// Opens and closes it from outside.
  final PolariscopeSwipeActionsController? controller;

  /// Called when it opens or closes.
  final ValueChanged<bool>? onOpenChanged;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final words = theme.textTheme.small.copyWith(
      fontVariations: const [FontVariation.weight(600)],
    );
    return RawSwipeActions(
      startActions: startActions,
      endActions: endActions,
      fullSwipe: fullSwipe,
      controller: controller,
      onOpenChanged: onOpenChanged,
      // As wide as the widest action's words, at any text size, within a
      // floor and a ceiling; past the ceiling the words take two lines.
      actionExtent: _extent(context, words),
      actionBuilder: (context, action, details) {
        final danger = action.isDestructiveAction;
        final ink = danger ? c.onDanger : c.ink;
        final ground = danger ? c.danger : c.raised;
        final lead = action.leading;
        final style = words.copyWith(color: ink);
        // While the row is part way open the key is narrower than its
        // words: they show once they fit, the glyph alone before that, and
        // nothing on a sliver, never squeezed a letter to a line.
        final face = LayoutBuilder(
          builder: (context, box) {
            final room = box.maxWidth - 12;
            final open = details.reveal >= 1;
            final wordsFit =
                open ||
                action.labelWidget != null ||
                _width(context, action.label, style) <= room;
            final glyphFits =
                lead != null &&
                room >= MediaQuery.textScalerOf(context).scale(20);
            return Relief(
              ground: ground,
              printed: danger,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (glyphFits)
                    IconTheme.merge(
                      data: IconThemeData(color: ink, size: 20),
                      child: lead,
                    ),
                  if (glyphFits && wordsFit) const Gap(4),
                  if (wordsFit)
                    action.labelWidget ??
                        Text(
                          action.label,
                          maxLines: open ? 2 : 1,
                          softWrap: open,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: style,
                        ),
                ],
              ),
            );
          },
        );
        return Padding(
          padding: const EdgeInsets.all(3),
          child: Moulding(
            kind: PolariscopeSwipeActions,
            merge: merge,
            mould: Mould(
              ground: ground,
              radius: 10,
              // A destructive action is printed in the warning ink; the
              // plastic round the print takes the stress.
              print: danger
                  ? MouldPrint(color: c.danger, keepsHue: true)
                  : null,
            ),
            pressed: pressedIn(details.states) || details.armed,
            focused: focusedIn(details.states),
            relieve: false,
            child: Center(child: face),
          ),
        );
      },
      child: child,
    );
  }

  static double _width(BuildContext context, String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final w = painter.width;
    painter.dispose();
    return w;
  }

  double _extent(BuildContext context, TextStyle style) {
    final scaler = MediaQuery.textScalerOf(context);
    var widest = 0.0;
    for (final a in [...startActions, ...endActions]) {
      if (a.labelWidget == null) {
        widest = math.max(widest, _width(context, a.label, style));
      }
    }
    final floor = math.max(84.0, scaler.scale(14) * 5);
    return (widest + 28).clamp(floor, math.max(floor, scaler.scale(14) * 11));
  }
}

/// A [PolariscopeTree]'s nodes, their children, which are open and which
/// are chosen.
typedef PolariscopeTreeController<T extends Object> = RawTreeController<T>;

/// Nested rows that open and close: the arrow keys walk them (right opens,
/// left closes or goes to the parent), Enter opens a leaf. A screen reader
/// hears each row's level and place.
///
/// {@category Data}
class PolariscopeTree<T extends Object> extends StatelessWidget {
  /// The tree of [controller]'s nodes, each read by [labelOf].
  const PolariscopeTree({
    super.key,
    required this.controller,
    required this.labelOf,
    this.iconOf,
    this.onActivate,
    this.semanticLabel,
  });

  /// The nodes.
  final PolariscopeTreeController<T> controller;

  /// A node's words.
  final String Function(T node) labelOf;

  /// A node's glyph; none when null.
  final Widget? Function(T node, {required bool expanded})? iconOf;

  /// Called when a node is opened (Enter, or a tap on a leaf).
  final ValueChanged<T>? onActivate;

  /// What a screen reader calls the tree.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final reduce = MediaQuery.disableAnimationsOf(context);
    return RawTree<T>(
      controller: controller,
      labelOf: labelOf,
      onActivate: onActivate,
      semanticLabel: semanticLabel,
      rowBuilder: (context, item) {
        final icon = iconOf?.call(item.row.node, expanded: item.expanded);
        final printed = item.selected;
        final ink = printed ? c.onKey : c.ink;
        final soft = printed
            ? c.onKey.withValues(alpha: kPrintedSoft)
            : c.inkSoft;
        final row = ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: 4 + item.row.depth * 20.0,
              end: 12,
            ),
            child: Row(
              children: [
                SizedBox.square(
                  dimension: 28,
                  child: item.hasChildren
                      ? GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          excludeFromSemantics: true,
                          onTap: item.toggle,
                          child: AnimatedRotation(
                            // The chevron points to the end, and turns
                            // down to open, either way round.
                            turns: item.expanded
                                ? (Directionality.of(context) ==
                                          TextDirection.rtl
                                      ? -0.25
                                      : 0.25)
                                : 0,
                            duration: reduce
                                ? Duration.zero
                                : const Duration(milliseconds: 180),
                            child: PolariscopeIcon(
                              PolariscopeIcons.chevronEnd,
                              size: 16,
                              color: soft,
                              applyTextScaling: false,
                            ),
                          ),
                        )
                      : null,
                ),
                if (icon != null) ...[
                  IconTheme.merge(
                    data: IconThemeData(color: soft, size: 18),
                    child: icon,
                  ),
                  const Gap(8),
                ],
                Expanded(
                  child: ReliefText(
                    labelOf(item.row.node),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.body.copyWith(
                      color: ink,
                      fontVariations: [
                        FontVariation.weight(item.selected ? 600 : 460),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
        return _RowGround(
          states: item.states,
          selected: item.selected,
          child: printed
              ? Relief(ground: c.key, printed: true, child: row)
              : row,
        );
      },
    );
  }
}
