/// Cyberdeck's container and data-display components: [CyberdeckDisclosure],
/// [CyberdeckTable], [CyberdeckDataTable], [CyberdeckDivider],
/// [CyberdeckScrollArea], [CyberdeckSplitView], [CyberdeckCarousel],
/// [CyberdeckReorderableList], [CyberdeckSwipeActions],
/// [CyberdeckRefreshIndicator], [CyberdeckTreeView], [CyberdeckTimeline],
/// [CyberdeckAvatar], [CyberdeckAvatarGroup], [CyberdeckBadge],
/// [CyberdeckMedia], and [CyberdeckDescriptionList].
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'button.dart';
import 'choices.dart' show CyberdeckCheckFace;
import 'feedback.dart' show CyberdeckSpinner;
import 'cut.dart';
import 'label.dart';
import 'lists.dart' show CyberdeckTagTone;
import 'theme.dart';
import 'wayfinding.dart' show CyberdeckPageDots;

/// An expandable cut accordion / collapsible panel with a crisp chevron and
/// linear expand motion.
///
/// ```dart
/// const CyberdeckDisclosure(title: 'Metadata', child: Text('ISBN 978-0-441-47812-5'))
/// ```
class CyberdeckDisclosure extends StatefulWidget {
  /// A collapsible section titled [title] revealing [child].
  const CyberdeckDisclosure({
    super.key,
    required this.title,
    required this.child,
    this.initiallyExpanded = false,
    this.style,
  });

  /// Header label.
  final String title;

  /// Body revealed while expanded.
  final Widget child;

  /// Whether the disclosure starts open.
  final bool initiallyExpanded;

  /// Overrides, over [CyberdeckThemeData.cardStyle].
  final CyberdeckStyle? style;

  @override
  State<CyberdeckDisclosure> createState() => _CyberdeckDisclosureState();
}

class _CyberdeckDisclosureState extends State<CyberdeckDisclosure> {
  late bool _open = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final layered = RawStyleOf([widget.style, theme.cardStyle], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
    );
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: layered.fill ?? c.surface,
        shape: border.copyWith(
          side: BorderSide(color: layered.edge ?? c.rule, width: theme.stroke),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RawButton(
            onPressed: () => setState(() => _open = !_open),
            semanticLabel: widget.title,
            semanticSelected: _open,
            builder: (context, states, _) {
              final focused = states.contains(WidgetState.focused);
              final hovered = states.contains(WidgetState.hovered);
              return RawTapTargetPadding(
                child: CyberdeckPips(
                  shown: focused,
                  color: c.focus,
                  border: border,
                  spec: const CyberdeckPipSpec.cut(10),
                  child: ColoredBox(
                    color: hovered
                        ? c.ink.withValues(alpha: 0.06)
                        : c.surface.withValues(alpha: 0),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: CyberdeckSpacing.regular,
                        vertical: CyberdeckSpacing.medium,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _open
                                ? LucideIcons.chevronDown
                                : (dir == TextDirection.rtl
                                      ? LucideIcons.chevronLeft
                                      : LucideIcons.chevronRight),
                            size: 16,
                            color: c.lineInk,
                          ),
                          const SizedBox(width: CyberdeckSpacing.small),
                          Expanded(
                            child: DefaultTextStyle(
                              style: cyberdeckLabelStyle(
                                context,
                                theme.textTheme.label,
                              ),
                              child: cyberdeckCaps(context, Text(widget.title)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          if (_open) ...[
            SizedBox(height: 1, child: ColoredBox(color: c.rule)),
            Padding(
              padding: const EdgeInsets.all(CyberdeckSpacing.regular),
              child: widget.child,
            ),
          ],
        ],
      ),
    );
  }
}

/// A static cut-framed data table with condensed column headers and ruled rows.
///
/// ```dart
/// const CyberdeckTable(columns: ['Title', 'Pages'], rows: [['Piranesi', '272']])
/// ```
class CyberdeckTable extends StatelessWidget {
  /// A static table with [columns] and string [rows].
  const CyberdeckTable({
    super.key,
    required this.columns,
    required this.rows,
    this.style,
  });

  /// Column header labels.
  final List<String> columns;

  /// Row cell strings matching [columns].
  final List<List<String>> rows;

  /// Overrides, over [CyberdeckThemeData.cardStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final layered = RawStyleOf([style, theme.cardStyle], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
    );
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: layered.fill ?? c.surface,
        shape: border.copyWith(
          side: BorderSide(color: layered.edge ?? c.edge, width: theme.stroke),
        ),
      ),
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: border, textDirection: dir),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: c.well,
                border: Border(
                  bottom: BorderSide(
                    color: c.fillEdge,
                    width: theme.stroke * 1.5,
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: CyberdeckSpacing.regular,
                  vertical: CyberdeckSpacing.small,
                ),
                child: Row(
                  children: [
                    for (final col in columns)
                      Expanded(
                        child: DefaultTextStyle(
                          style: cyberdeckLabelStyle(
                            context,
                            theme.textTheme.caption.copyWith(color: c.inkMuted),
                          ),
                          child: cyberdeckCaps(context, Text(col)),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            for (final (i, row) in rows.indexed)
              DecoratedBox(
                decoration: BoxDecoration(
                  border: i == rows.length - 1
                      ? null
                      : Border(bottom: BorderSide(color: c.rule)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: CyberdeckSpacing.regular,
                    vertical: CyberdeckSpacing.medium,
                  ),
                  child: Row(
                    children: [
                      for (final cell in row)
                        Expanded(
                          child: Text(
                            cell,
                            style: theme.textTheme.body,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A sortable, selectable, paginated data table built on ui_core's
/// [RawDataTable] and [RawDataTableController].
///
/// ```dart
/// CyberdeckDataTable<String>(controller: RawDataTableController(rows: const ['Piranesi'], columns: [RawDataColumn(id: 'title', label: 'Title', sortKey: (r) => r)]), cellBuilder: (context, row, col) => Text(row))
/// ```
class CyberdeckDataTable<R> extends StatelessWidget {
  /// A data table backed by [controller].
  const CyberdeckDataTable({
    super.key,
    required this.controller,
    required this.cellBuilder,
    this.selectable = true,
    this.onActivate,
    this.style,
  });

  /// Table state controller (rows, sort, filter, pagination, selection).
  final RawDataTableController<R> controller;

  /// Builds one cell for a row and column.
  final Widget Function(BuildContext context, R row, RawDataColumn<R> column)
  cellBuilder;

  /// Whether rows show selection checkboxes.
  final bool selectable;

  /// Called when a row is activated.
  final ValueChanged<R>? onActivate;

  /// Overrides, over [CyberdeckThemeData.cardStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final layered = RawStyleOf([style, theme.cardStyle], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
    );
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: layered.fill ?? c.surface,
        shape: border.copyWith(
          side: BorderSide(color: layered.edge ?? c.edge, width: theme.stroke),
        ),
      ),
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: border, textDirection: dir),
        child: RawDataTable<R>(
          controller: controller,
          selectable: selectable,
          onActivate: onActivate,
          headerRowBuilder: (context, cells) => DecoratedBox(
            decoration: BoxDecoration(
              color: c.well,
              border: Border(
                bottom: BorderSide(
                  color: c.fillEdge,
                  width: theme.stroke * 1.5,
                ),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: CyberdeckSpacing.regular,
                vertical: CyberdeckSpacing.small,
              ),
              child: Row(
                children: [
                  if (selectable) const SizedBox(width: 36),
                  for (final cell in cells) Expanded(child: cell),
                ],
              ),
            ),
          ),
          headerBuilder: (context, col, sort, states) => Padding(
            padding: const EdgeInsets.symmetric(
              vertical: CyberdeckSpacing.tight,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: DefaultTextStyle(
                    style: cyberdeckLabelStyle(
                      context,
                      theme.textTheme.caption.copyWith(
                        color: sort != null ? c.ink : c.inkMuted,
                      ),
                    ),
                    child: cyberdeckCaps(context, Text(col.label)),
                  ),
                ),
                if (sort != null) ...[
                  const SizedBox(width: CyberdeckSpacing.tight),
                  Icon(
                    sort == RawSortDirection.ascending
                        ? LucideIcons.chevronUp
                        : LucideIcons.chevronDown,
                    size: 14,
                    color: c.lineInk,
                  ),
                ],
              ],
            ),
          ),
          cellBuilder: cellBuilder,
          rowBuilder: (context, row, cells) {
            final sel = row.selected;
            final fill = sel ? c.fill : c.surface;
            final ink = sel ? c.onFill : c.ink;
            return DecoratedBox(
              decoration: BoxDecoration(
                color: fill,
                border: Border(bottom: BorderSide(color: c.rule)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: CyberdeckSpacing.regular,
                  vertical: CyberdeckSpacing.small,
                ),
                child: DefaultTextStyle(
                  style: theme.textTheme.body.copyWith(color: ink),
                  child: Row(
                    children: [
                      if (selectable)
                        SizedBox(
                          width: 36,
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: CyberdeckCheckFace(
                              value: sel,
                              states: row.states,
                            ),
                          ),
                        ),
                      for (final cell in cells) Expanded(child: cell),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// A horizontal datum divider rule, with optional centered [label] and end
/// diamonds obeying [CyberdeckEffects.connectors].
///
/// ```dart
/// const CyberdeckDivider(label: 'Reading notes')
/// ```
class CyberdeckDivider extends StatelessWidget {
  /// A horizontal divider.
  const CyberdeckDivider({super.key, this.label});

  /// Optional short label centered on the rule.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final showNodes = theme.effects.connectors;
    if (label == null) {
      return ExcludeSemantics(
        child: SizedBox(
          height: 8,
          width: double.infinity,
          child: CustomPaint(
            painter: _DividerPainter(
              ruleColor: c.rule,
              nodeColor: cyberdeckRailColor(c),
              showNodes: showNodes,
            ),
          ),
        ),
      );
    }
    return Row(
      children: [
        Expanded(
          child: SizedBox(height: 1, child: ColoredBox(color: c.rule)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: CyberdeckSpacing.small,
          ),
          child: DefaultTextStyle(
            style: cyberdeckLabelStyle(
              context,
              theme.textTheme.caption.copyWith(color: c.inkMuted),
            ),
            child: cyberdeckCaps(context, Text(label!)),
          ),
        ),
        Expanded(
          child: SizedBox(height: 1, child: ColoredBox(color: c.rule)),
        ),
      ],
    );
  }
}

class _DividerPainter extends CustomPainter {
  const _DividerPainter({
    required this.ruleColor,
    required this.nodeColor,
    required this.showNodes,
  });

  final Color ruleColor;
  final Color nodeColor;
  final bool showNodes;

  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height / 2;
    final inset = showNodes ? 6.0 : 0.0;
    canvas.drawLine(
      Offset(inset, cy),
      Offset(size.width - inset, cy),
      Paint()
        ..color = ruleColor
        ..strokeWidth = 1,
    );
    if (!showNodes) return;
    final p = Paint()..color = nodeColor;
    drawDeckDiamond(canvas, Offset(2.5, cy), 2.5, p);
    drawDeckDiamond(canvas, Offset(size.width - 2.5, cy), 2.5, p);
  }

  @override
  bool shouldRepaint(_DividerPainter old) =>
      old.ruleColor != ruleColor ||
      old.nodeColor != nodeColor ||
      old.showNodes != showNodes;
}

/// A flat chamfered scroll area with a crisp cut scrollbar built on ui_core's
/// [RawScrollArea].
///
/// ```dart
/// CyberdeckScrollArea(controller: ScrollController(), child: const SizedBox(height: 120))
/// ```
class CyberdeckScrollArea extends StatefulWidget {
  /// A scroll area wrapping [child].
  const CyberdeckScrollArea({
    super.key,
    required this.child,
    this.controller,
    this.visibility = RawScrollbarVisibility.always,
  });

  /// Scrollable content.
  final Widget child;

  /// Optional external scroll controller.
  final ScrollController? controller;

  /// Scrollbar visibility policy.
  final RawScrollbarVisibility visibility;

  @override
  State<CyberdeckScrollArea> createState() => _CyberdeckScrollAreaState();
}

class _CyberdeckScrollAreaState extends State<CyberdeckScrollArea> {
  ScrollController? _own;

  ScrollController get _controller =>
      widget.controller ?? (_own ??= ScrollController());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = CyberdeckTheme.of(context).colors;
    return RawScrollArea(
      controller: _controller,
      visibility: widget.visibility,
      thickness: 10,
      trackBuilder: (context, details) => ColoredBox(color: c.well),
      thumbBuilder: (context, details) {
        final active =
            details.states.contains(WidgetState.dragged) ||
            details.states.contains(WidgetState.hovered) ||
            details.states.contains(WidgetState.focused);
        return ColoredBox(
          color: active
              ? (c.brightness == Brightness.dark ? c.fill : c.fillEdge)
              : c.edge,
        );
      },
      child: widget.child,
    );
  }
}

/// A resizable two-pane split view built on ui_core's [RawSplitView].
///
/// ```dart
/// const CyberdeckSplitView(first: Text('List'), second: Text('Detail'))
/// ```
class CyberdeckSplitView extends StatelessWidget {
  /// A split view separating [first] and [second].
  const CyberdeckSplitView({
    super.key,
    required this.first,
    required this.second,
    this.axis = Axis.horizontal,
    this.initialFraction = 0.45,
    this.onChanged,
  });

  /// Leading pane.
  final Widget first;

  /// Trailing pane.
  final Widget second;

  /// Split direction.
  final Axis axis;

  /// Starting fraction of [first].
  final double initialFraction;

  /// Called as the split ratio changes.
  final ValueChanged<double>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = CyberdeckTheme.of(context).colors;
    return RawSplitView(
      first: first,
      second: second,
      axis: axis,
      initialFraction: initialFraction,
      onChanged: onChanged,
      dividerThickness: 6,
      dividerBuilder: (context, states, dividerAxis) {
        final active =
            states.contains(WidgetState.dragged) ||
            states.contains(WidgetState.focused) ||
            states.contains(WidgetState.hovered);
        return DecoratedBox(
          decoration: BoxDecoration(
            color: active ? c.fill : c.well,
            border: dividerAxis == Axis.horizontal
                ? Border.symmetric(vertical: BorderSide(color: c.rule))
                : Border.symmetric(horizontal: BorderSide(color: c.rule)),
          ),
          child: Center(
            child: SizedBox(
              width: dividerAxis == Axis.horizontal ? 2 : 24,
              height: dividerAxis == Axis.horizontal ? 24 : 2,
              child: ColoredBox(color: active ? c.onFill : c.edge),
            ),
          ),
        );
      },
    );
  }
}

/// A chamfered carousel with prev/next buttons and [CyberdeckPageDots] built
/// on ui_core's [RawCarousel].
///
/// ```dart
/// CyberdeckCarousel(itemCount: 3, itemBuilder: (context, i) => Center(child: Text('Slide ${i + 1}')))
/// ```
class CyberdeckCarousel extends StatelessWidget {
  /// A carousel displaying [itemCount] pages built by [itemBuilder].
  const CyberdeckCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.height = 180,
    this.semanticLabel,
  });

  /// Number of slides.
  final int itemCount;

  /// Builds each slide.
  final IndexedWidgetBuilder itemBuilder;

  /// Viewport height.
  final double height;

  /// What a screen reader calls the carousel.
  ///
  /// Null: the reader's word for it ([RawWidgetsLocalizations.carouselLabel]),
  /// in any of ui_core's languages; a string is shown as given.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final border = cyberdeckBorder(theme, RawCorner.large);
    final words = RawWidgetsLocalizations.of(context);
    return RawCarousel(
      itemCount: itemCount,
      itemBuilder: itemBuilder,
      semanticLabel: semanticLabel,
      layoutBuilder: (context, viewport, controls) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            decoration: ShapeDecoration(
              color: c.surface,
              shape: border.copyWith(
                side: BorderSide(color: c.edge, width: theme.stroke),
              ),
            ),
            child: ClipPath(
              clipper: ShapeBorderClipper(shape: border, textDirection: dir),
              child: SizedBox(height: height, child: viewport),
            ),
          ),
          const SizedBox(height: CyberdeckSpacing.small),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CyberdeckIconButton(
                icon: Icon(
                  dir == TextDirection.rtl
                      ? LucideIcons.chevronRight
                      : LucideIcons.chevronLeft,
                ),
                semanticLabel: words.previousPageTooltip,
                onPressed: controls.previous,
              ),
              CyberdeckPageDots(
                count: controls.count,
                selectedIndex: controls.page,
                onChanged: controls.goToPage,
              ),
              CyberdeckIconButton(
                icon: Icon(
                  dir == TextDirection.rtl
                      ? LucideIcons.chevronLeft
                      : LucideIcons.chevronRight,
                ),
                semanticLabel: words.nextPageTooltip,
                onPressed: controls.next,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A drag- and keyboard-reorderable list built on ui_core's
/// [RawReorderableList].
///
/// ```dart
/// CyberdeckReorderableList<String>(items: const ['Piranesi', 'Middlemarch'], labelOf: (s) => s, onReorder: (a, b) {})
/// ```
class CyberdeckReorderableList<T extends Object> extends StatelessWidget {
  /// A reorderable list of [items].
  const CyberdeckReorderableList({
    super.key,
    required this.items,
    required this.onReorder,
    required this.labelOf,
    this.shrinkWrap = true,
  });

  /// Ordered items.
  final List<T> items;

  /// Called when an item moves from index `from` to `to`.
  final void Function(int from, int to) onReorder;

  /// Display text for each item.
  final String Function(T item) labelOf;

  /// Whether to shrink-wrap to content height.
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    return RawReorderableList<T>(
      items: items,
      onReorder: onReorder,
      labelOf: labelOf,
      shrinkWrap: shrinkWrap,
      itemBuilder: (context, item, reorder) => DecoratedBox(
        decoration: BoxDecoration(
          color: c.surface,
          border: Border(bottom: BorderSide(color: c.rule)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: CyberdeckSpacing.medium,
            vertical: CyberdeckSpacing.small,
          ),
          child: Row(
            children: [
              reorder.buildHandle(
                (context, states, _) => RawTapTargetPadding(
                  child: Icon(
                    LucideIcons.gripVertical,
                    size: 18,
                    color: states.contains(WidgetState.focused)
                        ? c.focus
                        : c.inkMuted,
                  ),
                ),
              ),
              const SizedBox(width: CyberdeckSpacing.small),
              Expanded(child: Text(labelOf(item), style: theme.textTheme.body)),
            ],
          ),
        ),
      ),
    );
  }
}

/// A swipe-to-reveal action row built on ui_core's [RawSwipeActions].
///
/// ```dart
/// CyberdeckSwipeActions(endActions: [RawSwipeAction(label: 'Archive', onPressed: () {})], child: const Text('Piranesi'))
/// ```
class CyberdeckSwipeActions extends StatelessWidget {
  /// A swipeable wrapper around [child].
  const CyberdeckSwipeActions({
    super.key,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
  });

  /// Row content.
  final Widget child;

  /// Actions revealed from the reading start.
  final List<RawSwipeAction> startActions;

  /// Actions revealed from the reading end.
  final List<RawSwipeAction> endActions;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    return RawSwipeActions(
      startActions: startActions,
      endActions: endActions,
      actionBuilder: (context, action, details) {
        final fill = action.destructive ? c.danger : c.fill;
        final ink = action.destructive ? c.onDanger : c.onFill;
        return ColoredBox(
          color: fill,
          child: Center(
            child: DefaultTextStyle(
              style: cyberdeckLabelStyle(
                context,
                theme.textTheme.caption.copyWith(color: ink),
              ),
              child: cyberdeckCaps(context, Text(action.label)),
            ),
          ),
        );
      },
      child: child,
    );
  }
}

/// A pull-to-refresh wrapper showing [CyberdeckSpinner] built on ui_core's
/// [RawRefreshIndicator].
///
/// ```dart
/// CyberdeckRefreshIndicator(onRefresh: () async {}, child: ListView(children: const [Text('Row')]))
/// ```
class CyberdeckRefreshIndicator extends StatelessWidget {
  /// A pull-to-refresh wrapper calling [onRefresh].
  const CyberdeckRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  /// Async refresh callback.
  final Future<void> Function() onRefresh;

  /// Scrollable child.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawRefreshIndicator(
    onRefresh: onRefresh,
    indicatorBuilder: (context, details) => Center(
      child: details.extent > 4
          ? const CyberdeckSpinner(size: 24)
          : const SizedBox.shrink(),
    ),
    child: child,
  );
}

/// A hierarchical bus-indented tree view built on ui_core's [RawTree].
///
/// ```dart
/// CyberdeckTreeView<String>(controller: RawTreeController(roots: const ['Fiction'], childrenOf: (_) => const []), labelOf: (s) => s)
/// ```
class CyberdeckTreeView<T extends Object> extends StatelessWidget {
  /// A tree view driven by [controller].
  const CyberdeckTreeView({
    super.key,
    required this.controller,
    required this.labelOf,
    this.onActivate,
    this.semanticLabel,
  });

  /// Tree hierarchy, expansion, and selection controller.
  final RawTreeController<T> controller;

  /// Formats a node's display label.
  final String Function(T node) labelOf;

  /// Called when a node is activated.
  final ValueChanged<T>? onActivate;

  /// Screen-reader label.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    return RawTree<T>(
      controller: controller,
      labelOf: labelOf,
      onActivate: onActivate,
      semanticLabel: semanticLabel,
      rowBuilder: (context, item) {
        final sel = item.selected;
        final focused = item.states.contains(WidgetState.focused);
        final hovered = item.states.contains(WidgetState.hovered);
        // A wash over the row's own surface, never see-through.
        final fill = sel
            ? c.fill
            : focused
            ? Color.alphaBlend(c.ink.withValues(alpha: 0.08), c.surface)
            : hovered
            ? Color.alphaBlend(c.ink.withValues(alpha: 0.05), c.surface)
            : c.surface;
        final ink = sel ? c.onFill : c.ink;
        return ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: ColoredBox(
            color: fill,
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: CyberdeckSpacing.medium + item.row.depth * 20.0,
                end: CyberdeckSpacing.medium,
                top: CyberdeckSpacing.small,
                bottom: CyberdeckSpacing.small,
              ),
              child: Row(
                children: [
                  if (item.hasChildren)
                    GestureDetector(
                      onTap: item.toggle,
                      child: Icon(
                        item.expanded
                            ? LucideIcons.chevronDown
                            : (dir == TextDirection.rtl
                                  ? LucideIcons.chevronLeft
                                  : LucideIcons.chevronRight),
                        size: 16,
                        color: sel ? c.onFill : c.lineInk,
                      ),
                    )
                  else
                    const SizedBox(width: 16),
                  const SizedBox(width: CyberdeckSpacing.small),
                  Expanded(
                    child: Text(
                      labelOf(item.row.node),
                      style: theme.textTheme.body.copyWith(
                        color: ink,
                        fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// One event entry in a [CyberdeckTimeline].
@immutable
class CyberdeckTimelineItem {
  /// A timeline event with [title], optional [time] and [detail].
  const CyberdeckTimelineItem({
    required this.title,
    this.time,
    this.detail,
    this.active = false,
  });

  /// Event heading.
  final String title;

  /// Optional monospace timestamp.
  final String? time;

  /// Optional supporting body line.
  final String? detail;

  /// Highlights the node diamond in the fill ink.
  final bool active;
}

/// A vertical bus-spine timeline with 4-point diamond event nodes.
///
/// ```dart
/// const CyberdeckTimeline(items: [CyberdeckTimelineItem(title: 'Started Piranesi', time: 'NOV 20', active: true)])
/// ```
class CyberdeckTimeline extends StatelessWidget {
  /// A timeline plotting [items].
  const CyberdeckTimeline({super.key, required this.items});

  /// Ordered timeline entries.
  final List<CyberdeckTimelineItem> items;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, item) in items.indexed)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 24,
                  child: CustomPaint(
                    painter: _TimelineNodePainter(
                      nodeColor: item.active
                          ? (c.brightness == Brightness.dark
                                ? c.fill
                                : c.fillEdge)
                          : cyberdeckRailColor(c),
                      railColor: c.rule,
                      isFirst: i == 0,
                      isLast: i == items.length - 1,
                    ),
                  ),
                ),
                const SizedBox(width: CyberdeckSpacing.small),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: i == items.length - 1
                          ? 0
                          : CyberdeckSpacing.regular,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.title,
                                style: theme.textTheme.bodyStrong,
                              ),
                            ),
                            if (item.time != null)
                              Text(
                                item.time!,
                                style: theme.textTheme.mono.copyWith(
                                  fontSize: 11,
                                  color: c.inkMuted,
                                ),
                              ),
                          ],
                        ),
                        if (item.detail != null) ...[
                          const SizedBox(height: CyberdeckSpacing.tight),
                          Text(item.detail!, style: theme.textTheme.secondary),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _TimelineNodePainter extends CustomPainter {
  const _TimelineNodePainter({
    required this.nodeColor,
    required this.railColor,
    required this.isFirst,
    required this.isLast,
  });

  final Color nodeColor;
  final Color railColor;
  final bool isFirst;
  final bool isLast;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    const cy = 10.0;
    final rail = Paint()
      ..color = railColor
      ..strokeWidth = 1.5;
    if (!isFirst) canvas.drawLine(Offset(cx, 0), Offset(cx, cy - 5), rail);
    if (!isLast) {
      canvas.drawLine(Offset(cx, cy + 5), Offset(cx, size.height), rail);
    }
    drawDeckDiamond(canvas, Offset(cx, cy), 4.5, Paint()..color = nodeColor);
  }

  @override
  bool shouldRepaint(_TimelineNodePainter old) =>
      old.nodeColor != nodeColor ||
      old.railColor != railColor ||
      old.isFirst != isFirst ||
      old.isLast != isLast;
}

/// A 45° cut octagonal avatar badge displaying initials or an image slot.
///
/// ```dart
/// const CyberdeckAvatar(initials: 'UL')
/// ```
class CyberdeckAvatar extends StatelessWidget {
  /// An avatar displaying [initials] or [child].
  const CyberdeckAvatar({
    super.key,
    this.initials,
    this.child,
    this.size = 40,
    this.semanticLabel,
    this.style,
  });

  /// Short 1–2 letter initials.
  final String? initials;

  /// Optional custom image or glyph child.
  final Widget? child;

  /// Outer square size.
  final double size;

  /// Screen-reader label.
  final String? semanticLabel;

  /// Overrides, over [CyberdeckThemeData.tagStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final layered = RawStyleOf([style, theme.tagStyle], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.small,
      corners: layered.corners,
      shape: layered.shape,
    );
    return Semantics(
      label: semanticLabel ?? initials,
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: layered.fill ?? c.well,
            shape: border.copyWith(
              side: BorderSide(
                color: layered.edge ?? c.edge,
                width: theme.stroke * 1.5,
              ),
            ),
          ),
          child: ClipPath(
            clipper: ShapeBorderClipper(shape: border, textDirection: dir),
            child: Center(
              child:
                  child ??
                  Text(
                    (initials ?? '').toUpperCase(),
                    style: theme.textTheme.mono.copyWith(
                      fontSize: (size * 0.35).clamp(11.0, 18.0),
                      fontWeight: FontWeight.w700,
                      color: layered.foreground ?? c.ink,
                    ),
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A stepped row of [CyberdeckAvatar]s with an optional `+N` overflow badge.
///
/// ```dart
/// const CyberdeckAvatarGroup(avatars: [CyberdeckAvatar(initials: 'UL'), CyberdeckAvatar(initials: 'SC')], overflowCount: 3)
/// ```
class CyberdeckAvatarGroup extends StatelessWidget {
  /// A group displaying [avatars] and optional [overflowCount].
  const CyberdeckAvatarGroup({
    super.key,
    required this.avatars,
    this.overflowCount = 0,
    this.size = 36,
  });

  /// Visible avatars.
  final List<CyberdeckAvatar> avatars;

  /// Remaining count shown as `+N`.
  final int overflowCount;

  /// Diameter for the overflow tile.
  final double size;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: CyberdeckSpacing.tight,
    runSpacing: CyberdeckSpacing.tight,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      ...avatars,
      if (overflowCount > 0)
        CyberdeckAvatar(initials: '+$overflowCount', size: size),
    ],
  );
}

/// A compact 45° cut numeric count badge in Share Tech Mono.
///
/// ```dart
/// const CyberdeckBadge(count: 6)
/// ```
class CyberdeckBadge extends StatelessWidget {
  /// A badge displaying [count] or [label].
  const CyberdeckBadge({
    super.key,
    this.count,
    this.label,
    this.tone = CyberdeckTagTone.fill,
    this.style,
  });

  /// Numeric count to display.
  final int? count;

  /// Optional custom short text overriding [count].
  final String? label;

  /// Semantic color tone.
  final CyberdeckTagTone tone;

  /// Overrides, over [CyberdeckThemeData.tagStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.tagStyle], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.extraSmall,
      corners: layered.corners,
      shape: layered.shape,
    );
    final (fill, ink, edge) = switch (tone) {
      CyberdeckTagTone.fill => (c.fill, c.onFill, c.fillEdge),
      CyberdeckTagTone.danger => (c.danger, c.onDanger, c.danger),
      CyberdeckTagTone.info => (c.surface, c.info, c.info),
      CyberdeckTagTone.success => (c.surface, c.success, c.success),
      CyberdeckTagTone.warning => (c.surface, c.warning, c.warning),
      CyberdeckTagTone.neutral => (c.surface, c.ink, c.edge),
    };
    final text = label ?? '${count ?? 0}';
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: layered.fill ?? fill,
        shape: border.copyWith(
          side: BorderSide(color: layered.edge ?? edge, width: theme.stroke),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: CyberdeckSpacing.small,
          vertical: CyberdeckSpacing.tight,
        ),
        child: Text(
          text,
          style: theme.textTheme.mono.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: layered.foreground ?? ink,
          ),
        ),
      ),
    );
  }
}

/// A chamfered frame for a picture: [image] cut to the frame's corners, or,
/// while there is none or it fails to load, a schematic plate naming it.
///
/// ```dart
/// const CyberdeckMedia(image: AssetImage('assets/cover.webp'), semanticLabel: 'Book cover', aspectRatio: 3 / 4)
/// ```
class CyberdeckMedia extends StatelessWidget {
  /// A frame for [image], heard as [semanticLabel].
  const CyberdeckMedia({
    super.key,
    required this.semanticLabel,
    this.image,
    this.aspectRatio = 16 / 9,
    this.fit = BoxFit.cover,
    this.style,
  });

  /// What the picture shows, for a screen reader; the plate's caption while
  /// there is no picture.
  final String semanticLabel;

  /// The picture; null shows the plate.
  final ImageProvider? image;

  /// Frame aspect ratio.
  final double aspectRatio;

  /// Image fit inside the cut frame.
  final BoxFit fit;

  /// Overrides, over [CyberdeckThemeData.cardStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final layered = RawStyleOf([style, theme.cardStyle], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
    );
    final fallback = ColoredBox(
      color: c.well,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.image, size: 24, color: c.inkFaint),
            const SizedBox(height: CyberdeckSpacing.tight),
            Text(
              semanticLabel.toUpperCase(),
              style: theme.textTheme.mono.copyWith(
                fontSize: 11,
                color: c.inkMuted,
              ),
            ),
          ],
        ),
      ),
    );
    Widget content = fallback;
    if (image case final picture?) {
      content = Image(
        image: picture,
        fit: fit,
        excludeFromSemantics: true,
        errorBuilder: (context, error, stack) => fallback,
      );
    }
    return Semantics(
      image: true,
      label: semanticLabel,
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: layered.fill ?? c.well,
            shape: border.copyWith(
              side: BorderSide(
                color: layered.edge ?? c.edge,
                width: theme.stroke,
              ),
            ),
          ),
          child: ClipPath(
            clipper: ShapeBorderClipper(shape: border, textDirection: dir),
            child: content,
          ),
        ),
      ),
    );
  }
}

/// One key-value specification row in a [CyberdeckDescriptionList].
@immutable
class CyberdeckDescriptionEntry {
  /// A key-value entry pairing [term] with [value].
  const CyberdeckDescriptionEntry({required this.term, required this.value});

  /// Left-hand key label.
  final String term;

  /// Right-hand value readout.
  final String value;
}

/// A ruled key-value specification list framed in a flat cut container.
///
/// ```dart
/// const CyberdeckDescriptionList(entries: [CyberdeckDescriptionEntry(term: 'Pages', value: '304')])
/// ```
class CyberdeckDescriptionList extends StatelessWidget {
  /// A description list showing [entries].
  const CyberdeckDescriptionList({
    super.key,
    required this.entries,
    this.style,
  });

  /// Ordered key-value rows.
  final List<CyberdeckDescriptionEntry> entries;

  /// Overrides, over [CyberdeckThemeData.cardStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.cardStyle], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
    );
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: layered.fill ?? c.surface,
        shape: border.copyWith(
          side: BorderSide(color: layered.edge ?? c.rule, width: theme.stroke),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, entry) in entries.indexed)
            DecoratedBox(
              decoration: BoxDecoration(
                border: i == entries.length - 1
                    ? null
                    : Border(bottom: BorderSide(color: c.rule)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: CyberdeckSpacing.regular,
                  vertical: CyberdeckSpacing.medium,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: DefaultTextStyle(
                        style: cyberdeckLabelStyle(
                          context,
                          theme.textTheme.caption.copyWith(color: c.inkMuted),
                        ),
                        child: cyberdeckCaps(context, Text(entry.term)),
                      ),
                    ),
                    const SizedBox(width: CyberdeckSpacing.medium),
                    Text(
                      entry.value,
                      style: theme.textTheme.mono.copyWith(
                        fontWeight: FontWeight.w700,
                        color: c.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
