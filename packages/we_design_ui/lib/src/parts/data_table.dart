import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'choices.dart';
import 'common.dart';
import 'opening.dart';
import 'row_face.dart';
import 'row_place.dart';

/// A column of a [WeDataTable].
///
/// {@category Containers}
typedef WeDataColumn<R> = RawDataColumn<R>;

/// The rows and columns of a [WeDataTable], and how they are sorted, which page
/// is shown and which rows are selected.
///
/// {@category Containers}
typedef WeDataTableController<R> = RawDataTableController<R>;

/// A table whose rows can be sorted, selected and shown in pages.
///
/// The arrow keys move between the rows and Space selects one. With
/// [detailBuilder] a row can open to show more.
///
/// For a table without all this, use a [WeTable].
///
/// ```dart
/// WeDataTable<Item>(
///   controller: stock,
///   cellBuilder: (context, item, column) => Text(
///     column.id == 'name' ? item.name : '${item.count}',
///   ),
///   onActivate: open,
/// )
/// ```
///
/// {@category Containers}
class WeDataTable<R> extends StatelessWidget {
  /// A table with the rows of [controller].
  const WeDataTable({
    super.key,
    required this.controller,
    required this.cellBuilder,
    this.selectable = true,
    this.onActivate,
    this.detailBuilder,
    this.flexOf,
    this.selectAllLabel,
    this.style,
  });

  /// The rows and columns, and what is sorted, shown and selected.
  final WeDataTableController<R> controller;

  /// Builds a cell.
  final Widget Function(BuildContext context, R row, WeDataColumn<R> column)
  cellBuilder;

  /// Whether rows can be selected, with a checkbox in each.
  final bool selectable;

  /// Called with a row on Enter, or when it is pressed if rows can't be
  /// selected.
  final ValueChanged<R>? onActivate;

  /// Builds more about a row, which an arrow opens below it; null for a row
  /// without more.
  final Widget? Function(BuildContext context, R row)? detailBuilder;

  /// The share of the width that a column gets; 1 for each when null.
  final int Function(WeDataColumn<R> column)? flexOf;

  /// The name of the checkbox in the header for a screen reader; "Select all"
  /// in the app's language when null.
  final String? selectAllLabel;

  /// Its style, over [WeThemeData.dataTableStyle]. `padding` is that of a cell,
  /// and the height of `minimumSize` that of a row.
  ///
  /// Doesn't use `side`, `shadows`, `iconColor` and `iconSize`.
  final WeStyle? style;

  static const double _box = 56, _arrow = 40;

  // What stands before the first column.
  double get _before =>
      (selectable ? _box : 0) + (detailBuilder == null ? 0 : _arrow);

  int _flex(WeDataColumn<R> column) => flexOf?.call(column) ?? 1;

  // The least width at which every column has room for its heading, and for a
  // word or two under it.
  double _least(BuildContext context, TextStyle head) {
    final scaler = MediaQuery.textScalerOf(context);
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: scaler,
      maxLines: 1,
    );
    final all = controller.columns.fold(0, (sum, c) => sum + _flex(c));
    var least = 0.0;
    for (final column in controller.columns) {
      painter
        ..text = TextSpan(text: column.label, style: head)
        ..layout();
      final words = painter.width + 16 + (column.sortable ? 20 : 0);
      final need = math.max(words, scaler.scale(84));
      least = math.max(least, need * all / _flex(column));
    }
    painter.dispose();
    return least + _before + weSide;
  }

  // The first column begins, and the last one ends, 16 from the side.
  Widget _across(List<Widget> cells) => Row(
    children: [
      if (_before == 0) const SizedBox(width: 8),
      for (final (i, column) in controller.columns.indexed)
        Expanded(flex: _flex(column), child: cells[i]),
      const SizedBox(width: 8),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final theme = WeTheme.of(context);
    final layers = [style, theme.dataTableStyle];
    final c = theme.colors;
    final head = theme.textTheme.secondary;
    // In a group its last row has the corners at the foot of the block.
    final foot = weRowCorners(
      WeRowPlace.maybeOf(context)?.resolve(Directionality.of(context)),
      isFirst: false,
      isLast: true,
    );
    // Tab goes through the box and the headings, then the rows.
    Widget table({double? inView}) => FocusTraversalGroup(
      policy: WidgetOrderTraversalPolicy(
        requestFocusCallback: FocusTraversalGroup.maybeOf(context)
            ?.requestFocusCallback,
      ),
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => RawDataTable<R>(
          controller: controller,
          selectable: selectable,
          onActivate: onActivate,
          detailBuilder: detailBuilder,
          viewportWidth: inView,
          motion: weOpeningMotion,
          detailRowBuilder: (context, row, detail, animation) =>
              _detail(context, layers, detail, animation),
          mouseCursor: WePart.cursor(layers),
          headerRowBuilder: (context, cells) => ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: WePart(context, layers, const {}).headHeight,
            ),
            child: Row(
              children: [
                if (detailBuilder != null) const SizedBox(width: _arrow),
                if (selectable)
                  SizedBox(
                    width: _box,
                    child: Center(
                      child: WeCheckbox(
                        value: switch (controller.pageSelection) {
                          RawDataTableSelection.all => true,
                          RawDataTableSelection.some => null,
                          RawDataTableSelection.none => false,
                        },
                        tristate: true,
                        semanticLabel:
                            selectAllLabel ??
                            RawWidgetsLocalizations.of(context)
                                .selectAllButtonLabel,
                        onChanged: (_) => controller.togglePage(),
                      ),
                    ),
                  ),
                Expanded(child: _across(cells)),
              ],
            ),
          ),
          headerBuilder: (context, column, sort, states) =>
              _heading(WePart(context, layers, states), column, sort, head),
          cellBuilder: (context, row, column) {
            final part = WePart(context, layers, const {});
            return Padding(
              padding: part.padding(const EdgeInsets.all(8)),
              child: Align(
                alignment: column.numeric
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                heightFactor: 1,
                child: DefaultTextStyle(
                  style: part
                      .text(theme.textTheme.body, part.ink(c.ink))
                      .copyWith(
                        fontFeatures: column.numeric
                            ? const [FontFeature.tabularFigures()]
                            : null,
                      ),
                  textAlign: column.numeric ? TextAlign.end : TextAlign.start,
                  child: cellBuilder(context, row, column),
                ),
              ),
            );
          },
          rowBuilder: (context, row, cells) {
            final part = WePart(context, layers, row.states);
            final least = part.look.minimumSize?.height;
            return DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: c.line, width: weLine),
                ),
              ),
              child: part.surface(
                weRowFace(
                  part,
                  selected: row.selected,
                  // The last row ends in the corners of its block.
                  corners:
                      row.index == controller.pageRows.length - 1 &&
                          !row.isExpanded
                      ? foot
                      : BorderRadius.zero,
                ),
                rim: false,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: least ?? part.rowHeight,
                  ),
                  child: Row(
                    children: [
                      if (detailBuilder != null)
                        SizedBox(
                          width: _arrow,
                          child: switch (row.toggleExpanded) {
                            null => null,
                            final toggle => _RowArrow(
                              isOpen: row.isExpanded,
                              onTap: toggle,
                            ),
                          },
                        ),
                      if (selectable)
                        SizedBox(
                          width: _box,
                          // The row says that it is chosen, and takes the
                          // press: its box is for the eye.
                          child: ExcludeFocus(
                            child: ExcludeSemantics(
                              child: IgnorePointer(
                                child: Center(
                                  child: WeCheckbox(
                                    value: row.selected,
                                    onChanged: (_) {},
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      Expanded(
                        child: WeOnFill(
                          fill: row.selected
                              ? part.look.backgroundColor ?? weRowChosen(c)
                              : null,
                          ink: part.look.foregroundColor ?? c.ink,
                          child: _across(cells),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, box) {
        final least = _least(context, head);
        if (box.maxWidth >= least) return table();
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: least,
            child: table(inView: box.maxWidth),
          ),
        );
      },
    );
  }

  // What is inside a row stands on grey under it, from the row's words on.
  Widget _detail(
    BuildContext context,
    List<WeStyle?> layers,
    Widget detail,
    Animation<double> animation,
  ) {
    final part = WePart(context, layers, const {});
    final c = part.colors;
    return SizeTransition(
      sizeFactor: animation,
      alignment: Alignment.topCenter,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: math.max(weSide, _before + 8),
          end: weSide,
          bottom: weSide,
        ),
        child: WeSurface(
          face: WeFace(fill: c.fill, radius: part.corners.control),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              child: DefaultTextStyle(
                style: part.text(part.type.body, part.ink(c.ink)),
                child: detail,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _heading(
    WePart part,
    WeDataColumn<R> column,
    RawSortDirection? sort,
    TextStyle head,
  ) {
    final c = part.colors;
    final ink = sort != null ? c.ink : c.inkMuted;
    final words = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: weWords(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: column.labelWidget ?? Text(column.label)),
            if (column.sortable) ...[
              const SizedBox(width: 4),
              Builder(
                builder: (context) =>
                    part.theme.glyphs.build(context, switch (sort) {
                      RawSortDirection.ascending => RawGlyph.sortAscending,
                      RawSortDirection.descending => RawGlyph.sortDescending,
                      null => RawGlyph.sortable,
                    }),
              ),
            ],
          ],
        ),
        style: head.copyWith(color: ink),
        icon: sort == null ? c.inkOff : ink,
        iconSize: 16,
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Align(
        alignment: column.numeric
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: column.sortable
            ? part.surface(
                weRowFace(part, radius: part.corners.tag),
                rim: false,
                child: words,
              )
            : words,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<WeDataTableController<R>>('controller', controller),
      )
      ..add(FlagProperty('selectable', value: selectable, ifTrue: 'selectable'))
      ..add(ObjectFlagProperty.has('detailBuilder', detailBuilder))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

// The arrow at a row's start, which turns down as the row opens. The row says
// whether it is open, and opens by the arrow keys.
class _RowArrow extends StatefulWidget {
  const _RowArrow({required this.isOpen, required this.onTap});

  final bool isOpen;
  final VoidCallback onTap;

  @override
  State<_RowArrow> createState() => _RowArrowState();
}

class _RowArrowState extends State<_RowArrow> {
  bool _over = false, _down = false;

  @override
  Widget build(BuildContext context) {
    final part = WePart(context, const [], {
      if (_over) WidgetState.hovered,
      if (_down) WidgetState.pressed,
    });
    final c = part.colors;
    return ExcludeSemantics(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _over = true),
        onExit: (_) => setState(() => _over = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _down = true),
          onTapUp: (_) => setState(() => _down = false),
          onTapCancel: () => setState(() => _down = false),
          onTap: widget.onTap,
          child: SizedBox(
            height: part.headHeight,
            child: Center(
              child: part.surface(
                WeFace(veil: part.veil, radius: part.corners.control),
                rim: false,
                child: SizedBox.square(
                  dimension: 28,
                  child: AnimatedRotation(
                    turns: !widget.isOpen
                        ? 0
                        : part.direction == TextDirection.rtl
                        ? -0.25
                        : 0.25,
                    duration: rawReduceMotionOf(context)
                        ? Duration.zero
                        : weSlow,
                    curve: weEase,
                    child: Center(
                      child: WeIcon(
                        WeIcons.arrow,
                        applyTextScaling: false,
                        color: c.inkFaint,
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
  }
}
