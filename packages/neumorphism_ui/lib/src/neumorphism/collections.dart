// Collections whose behaviour is ui_core's and whose every pixel is the look's: the data table, the scroll area, the
// resizable panels, the reorderable list, swipe actions, pull to refresh and the tree. A row that is chosen or held is
// pressed into the wall, in its own outline, with a breath of the pigment; the pointer resting on one changes nothing.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'helpers/icon_slot.dart';

import 'entries.dart';
import 'frames.dart';
import 'helpers/cell_bank.dart' show neumorphicFadedScroll;
import 'helpers/cap_label.dart';
import 'helpers/geometry.dart'
    show neumorphicLinearGradient, NeumorphicOneAxisClipper;
import 'helpers/panel.dart';
import 'helpers/pointer_depth.dart';
import 'localizations.dart';
import 'moves.dart';
import 'ornaments.dart';
import 'rows.dart' show NeumorphicListPosition;
import 'chrome_metrics.dart';
import 'theme.dart';
import 'helpers/relief.dart';
import 'component_themes.dart';
import 'styled.dart';
import 'helpers/moulded.dart';
import 'helpers/corners.dart';

import 'helpers/slot.dart';
import 'helpers/inner_shade.dart' show NeumorphicOutline;

OutlinedBorder _rowShape(NeumorphicThemeData t) =>
    t.shapes.corner(t.shapes.control);

/// A row between two lines. With [sunk] it is pressed in, and with the keyboard focus it is raised.
Widget _row(
  BuildContext context, {
  required Set<WidgetState> states,
  required bool sunk,
  required bool rule,
  required Widget child,
  RawStyleOf? look,
}) {
  final t = NeumorphicTheme.of(context);
  // A style's shape cuts the row's band, its fill washes it and its relief presses it.
  final shape = look == null
      ? _rowShape(t)
      : neumorphicCut(context, look, _rowShape(t));
  final relief = look == null ? t.reliefDepth : neumorphicElevation(t, look);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (rule) const NeumorphicEngraved(),
      Padding(
        padding: const EdgeInsets.all(4),
        child: CustomPaint(
          painter: sunk
              ? NeumorphicPanelRowRelief(
                  t.colors,
                  relief,
                  look?.backgroundColor,
                  shape,
                )
              : null,
          foregroundPainter: states.contains(WidgetState.focused)
              ? neumorphicFocusLift(t, shape)
              : sunk
              ? null
              : neumorphicPointerSwell(t, shape, states),
          child: child,
        ),
      ),
    ],
  );
}

/// A table whose rows can be sorted, selected and shown in pages. A press on the name of a column sorts by it, and with
/// [detailBuilder] a row opens to show more below it.
///
/// ```dart
/// NeumorphicDataTable<Map<String, String>>(semanticLabel: 'Bookings', controller: bookings, cell: (booking, column) => booking[column.id] ?? '')
/// ```
class NeumorphicDataTable<R> extends StatelessWidget {
  /// A table with the rows of [controller].
  const NeumorphicDataTable({
    super.key,
    this.style,
    required this.controller,
    required this.cell,
    this.cellBuilder,
    this.selectable = true,
    this.onActivate,
    this.detailBuilder,
    this.semanticLabel,
  });

  /// The rows and columns, with their sorting, selection and page.
  final RawDataTableController<R> controller;

  /// The text of a cell. It shows if there is no [cellBuilder]; a screen reader and the width of the columns always use
  /// it.
  final String Function(R row, RawDataColumn<R> column) cell;

  /// A widget for a cell, in place of the text from [cell].
  final Widget Function(BuildContext context, R row, RawDataColumn<R> column)?
  cellBuilder;

  /// Whether rows can be selected, with a checkbox in each.
  final bool selectable;

  /// Called with a row on Enter, or when it is pressed if rows can't be
  /// selected.
  final ValueChanged<R>? onActivate;

  /// What shows below a row when it is open; null for a row that can't be opened. The [controller] knows which rows are
  /// open.
  final Widget? Function(BuildContext context, R row)? detailBuilder;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style; it overrides [NeumorphicThemeData.dataTableStyle].
  ///
  /// Doesn't use `sideColor` and `side`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final words = NeumorphicLocalizations.of(context);
    final look = neumorphicStyleOf([
      style,
      t.dataTableStyle,
    ], NeumorphicStatesScope.of(context));
    final cellPadding =
        look.padding(Directionality.of(context)) ??
        const EdgeInsets.symmetric(horizontal: 8, vertical: 12);
    // The chevrons' column, at the rows' start: a finger's width.
    final target = NeumorphicChromeMetrics.targetOf(context).width;
    final chevrons = detailBuilder == null ? 0.0 : target;
    final motion = NeumorphicMotion.of(context);
    Widget box(RawDataColumn<R> column, Widget child) => Expanded(
      flex: column.numeric ? 2 : 3,
      child: Align(
        alignment: column.numeric
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: child,
      ),
    );
    return Semantics(
      label: semanticLabel,
      container: true,
      explicitChildNodes: true,
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Sideways(
              least: _least(context, t) + chevrons,
              builder: (context, width) => RawDataTable<R>(
                controller: controller,
                selectable: selectable,
                onActivate: onActivate,
                detailBuilder: detailBuilder,
                // Scrolled sideways, what is inside a row stays in view.
                viewportWidth: width,
                motion: RawMotion.timed(
                  duration: motion.raise,
                  curve: motion.standard,
                ),
                // A groove in the table, its words in line with the row's.
                detailRowBuilder: (context, row, detail, animation) =>
                    SizeTransition(
                      sizeFactor: animation,
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: EdgeInsetsDirectional.only(
                          start:
                              4 +
                              chevrons +
                              (selectable ? target : 0) +
                              cellPadding.left -
                              _detailInset,
                          bottom: _detailInset,
                        ),
                        child: NeumorphicSurface(
                          cast: NeumorphicSurfaceLevel.groove,
                          padding: const EdgeInsets.symmetric(
                            horizontal: _detailInset,
                            vertical: 8,
                          ),
                          child: SizedBox(
                            width: double.infinity,
                            child: DefaultTextStyle.merge(
                              style: t.textTheme.body
                                  .merge(look.textStyle)
                                  .copyWith(color: look.foregroundColor),
                              child: detail,
                            ),
                          ),
                        ),
                      ),
                    ),
                headerRowBuilder: (context, cells) => Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        children: [
                          if (chevrons > 0) SizedBox(width: chevrons),
                          if (selectable)
                            NeumorphicCheckbox(
                              value: switch (controller.pageSelection) {
                                RawDataTableSelection.all => true,
                                RawDataTableSelection.none => false,
                                RawDataTableSelection.some => null,
                              },
                              tristate: true,
                              semanticLabel: words.selectAllRows,
                              onChanged: (_) => controller.togglePage(),
                            ),
                          for (final (i, column) in controller.columns.indexed)
                            box(column, cells[i]),
                        ],
                      ),
                    ),
                    const NeumorphicEngraved(),
                  ],
                ),
                headerBuilder: (context, column, sort, states) {
                  final head = neumorphicStyleOf([
                    style,
                    t.dataTableStyle,
                  ], states);
                  final shape = neumorphicCut(context, head, _rowShape(t));
                  return CustomPaint(
                    painter: states.contains(WidgetState.pressed)
                        ? NeumorphicPanelRowRelief(
                            c,
                            neumorphicElevation(t, head),
                            head.backgroundColor,
                            shape,
                          )
                        : null,
                    foregroundPainter: states.contains(WidgetState.focused)
                        ? neumorphicFocusLift(t, shape)
                        : neumorphicPointerSwell(t, shape, states),
                    child: ConstrainedBox(
                      constraints: neumorphicSizeConstraints(
                        head,
                        BoxConstraints(
                          minWidth: NeumorphicChromeMetrics.targetOf(context)
                              .width,
                          minHeight: NeumorphicChromeMetrics.targetOf(context)
                              .height,
                        ),
                      ),
                      child: Padding(
                        padding: cellPadding,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                column.label,
                                style: t.textTheme.caption
                                    .copyWith(
                                      color: sort == null
                                          ? c.textTertiary
                                          : c.text,
                                      fontWeight: FontWeight.w700,
                                    )
                                    .merge(head.textStyle)
                                    .copyWith(color: head.foregroundColor),
                              ),
                            ),
                            if (sort != null) ...[
                              const SizedBox(width: 4),
                              Transform.rotate(
                                angle: sort == RawSortDirection.ascending
                                    ? math.pi
                                    : 0,
                                child: neumorphicGlyph(
                                  context,
                                  RawGlyph.expand,
                                  size: head.iconSize ?? 14,
                                  color: c.pigmentTextOnTint,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
                cellBuilder: (context, row, column) => Padding(
                  padding: cellPadding,
                  child: neumorphicText(
                    cellBuilder?.call(context, row, column) ??
                        Text(cell(row, column)),
                    style:
                        (column.numeric
                                ? t.textTheme.body.tabular
                                : t.textTheme.body)
                            .merge(look.textStyle)
                            .copyWith(color: look.foregroundColor),
                    textAlign: column.numeric ? TextAlign.end : TextAlign.start,
                  ),
                ),
                rowBuilder: (context, row, cells) => _row(
                  context,
                  look: neumorphicStyleOf(
                    [style, t.dataTableStyle],
                    {...row.states, if (row.selected) WidgetState.selected},
                  ),
                  states: row.states,
                  sunk:
                      row.selected || row.states.contains(WidgetState.pressed),
                  rule: row.index > 0,
                  child: Row(
                    children: [
                      if (chevrons > 0)
                        SizedBox(
                          width: chevrons,
                          child: switch (row.toggleExpanded) {
                            null => null,
                            final toggle => _RowChevron(
                              isOpen: row.isExpanded,
                              onPressed: toggle,
                            ),
                          },
                        ),
                      if (selectable)
                        NeumorphicCheckbox(
                          value: row.selected,
                          semanticLabel: words.select(
                            cell(row.row, controller.columns.first),
                          ),
                          onChanged: (_) => row.toggle(),
                        ),
                      for (final (i, column) in controller.columns.indexed)
                        box(column, cells[i]),
                    ],
                  ),
                ),
              ),
            ),
            if (controller.pageCount > 1)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: NeumorphicPagination(
                  count: controller.pageCount,
                  page: controller.page,
                  onChanged: controller.goToPage,
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// The smallest width at which each column has space for its longest word. In less space the table scrolls sideways.
  double _least(BuildContext context, NeumorphicThemeData t) {
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    double widest(String text, TextStyle style) {
      var most = 0.0;
      for (final word in text.split(RegExp(r'\s+'))) {
        if (word.isEmpty) continue;
        final painter = TextPainter(
          text: TextSpan(text: word, style: style),
          textDirection: direction,
          textScaler: scaler,
          maxLines: 1,
        )..layout();
        most = math.max(most, painter.width);
        painter.dispose();
      }
      return most;
    }

    final own = neumorphicStyleOf([style, t.dataTableStyle], const {});
    final head = t.textTheme.caption
        .copyWith(fontWeight: FontWeight.w700)
        .merge(own.textStyle);
    final flexes = [
      for (final column in controller.columns) column.numeric ? 2 : 3,
    ];
    final total = flexes.fold<int>(0, (a, b) => a + b);
    var least = 0.0;
    for (final (i, column) in controller.columns.indexed) {
      // A header holds its words and the sort mark; a cell its words; both 8 in from each side.
      var need = widest(column.label, head) + 18;
      for (final row in controller.pageRows) {
        final words =
            (column.numeric ? t.textTheme.body.tabular : t.textTheme.body)
                .merge(own.textStyle);
        need = math.max(need, widest(cell(row, column), words));
      }
      least = math.max(least, (need + 16) * total / flexes[i]);
    }
    // The row's own inset and the checkbox's target.
    return least +
        8 +
        (selectable ? NeumorphicChromeMetrics.targetOf(context).width : 0);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(
        DiagnosticsProperty<RawDataTableController<R>>(
          'controller',
          controller,
        ),
      )
      ..add(
        ObjectFlagProperty<String Function(R row, RawDataColumn<R> column)>.has(
          'cell',
          cell,
        ),
      )
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext, R, RawDataColumn<R>)
        >.has('cellBuilder', cellBuilder),
      )
      ..add(
        DiagnosticsProperty<bool>('selectable', selectable, defaultValue: true),
      )
      ..add(ObjectFlagProperty<ValueChanged<R>>.has('onActivate', onActivate))
      ..add(ObjectFlagProperty.has('detailBuilder', detailBuilder))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

// The room round what is inside a row, in its groove.
const double _detailInset = 12;

// The chevron at a row's start, which turns down as the row opens and sinks a little under the pointer, as a tree's. The
// row itself says whether it is open, and opens by the arrow keys.
class _RowChevron extends StatelessWidget {
  const _RowChevron({required this.isOpen, required this.onPressed});

  final bool isOpen;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final motion = NeumorphicMotion.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return ExcludeSemantics(
      child: ExcludeFocus(
        child: RawButton(
          onPressed: onPressed,
          builder: (context, states, _) => SizedBox(
            height: NeumorphicChromeMetrics.targetOf(context).height,
            child: Center(
              child: SizedBox.square(
                dimension: 36,
                child: CustomPaint(
                  painter: states.contains(WidgetState.pressed)
                      ? NeumorphicPanelRowRelief(
                          c,
                          t.reliefDepth,
                          null,
                          neumorphicHeldKey(t) ?? t.shapes.circle(36),
                        )
                      : states.contains(WidgetState.hovered)
                      ? NeumorphicPanelRowRaise(
                          c,
                          t.reliefDepth,
                          neumorphicHeldKey(t) ?? t.shapes.circle(36),
                        )
                      : null,
                  child: Center(
                    child: AnimatedRotation(
                      turns: isOpen ? 0 : (rtl ? .25 : -.25),
                      duration: motion.state,
                      curve: motion.standard,
                      child: neumorphicGlyph(
                        context,
                        RawGlyph.expand,
                        size: 18,
                        color: isOpen ? c.text : c.textSecondary,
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

/// A table that scrolls sideways if there is less space than [least].
class _Sideways extends StatelessWidget {
  const _Sideways({required this.least, required this.builder});

  final double least;
  final Widget Function(BuildContext context, double? space) builder;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => box.maxWidth >= least
        ? builder(context, null)
        // Its ends fade where more columns lie beyond them: cut square, a column past the edge would simply be gone.
        : neumorphicFadedScroll(
            padding: EdgeInsets.zero,
            child: SizedBox(
              width: least,
              child: builder(context, box.maxWidth),
            ),
          ),
  );
}

/// A scrolling area with a scroll bar, which shows while the area scrolls or a mouse is over it. The arrow keys, Page
/// Up and Page Down scroll it too.
///
/// ```dart
/// NeumorphicScrollArea(semanticLabel: 'Notes', child: ListView(children: rows))
/// ```
class NeumorphicScrollArea extends StatefulWidget {
  /// A scroll area round [child], which scrolls with [controller].
  const NeumorphicScrollArea({
    super.key,
    this.style,
    this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.semanticLabel,
    this.thumbVisibility = false,
    this.focusNode,
    this.autofocus = false,
  });

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The scroll controller. Give the same one to [child], and dispose it yourself. If it is null, [child] needs none
  /// either.
  final ScrollController? controller;

  /// The scrolling widget.
  final Widget child;

  /// Which way it scrolls.
  final Axis axis;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether the scroll bar always shows.
  final bool thumbVisibility;

  /// The style; it overrides [NeumorphicThemeData.scrollbarStyle]. It is for the scroll bar; `maximumSize` or
  /// `fixedSize` sets its thickness.
  ///
  /// Doesn't use `foregroundColor`, `sideColor`, `textStyle`, `iconSize` and `depth`.
  final NeumorphicStyle? style;
  @override
  State<NeumorphicScrollArea> createState() => _NeumorphicScrollAreaState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      )
      ..add(
        DiagnosticsProperty<ScrollController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(EnumProperty<Axis>('axis', axis, defaultValue: Axis.vertical))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool>(
          'thumbVisibility',
          thumbVisibility,
          defaultValue: false,
        ),
      );
  }
}

class _NeumorphicScrollAreaState extends State<NeumorphicScrollArea> {
  // The region's own controller, while the caller hands in none.
  ScrollController? _own;

  ScrollController get _controller =>
      widget.controller ?? (_own ??= ScrollController());

  @override
  void didUpdateWidget(NeumorphicScrollArea oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A controller handed in takes over from the region's own, which goes; one taken away leaves a new own one to
    // be made at the next build.
    if (widget.controller != null && _own != null) {
      _own!.dispose();
      _own = null;
    }
  }

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final look = neumorphicStyleOf([widget.style, t.scrollbarStyle], const {});
    final region = neumorphicCut(context, look, t.shapes.corner(t.shapes.well));
    final thickness = neumorphicSizeOf(look, const Size(12, 12)).width;
    final controller = _controller;
    final handed = widget.controller != null;
    return RawScrollArea(
      controller: controller,
      axis: widget.axis,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      thickness: thickness,
      semanticLabel: widget.semanticLabel,
      visibility: widget.thumbVisibility
          ? RawScrollbarVisibility.always
          : RawScrollbarVisibility.auto,
      thumbBuilder: (context, thumb) {
        final held = thumb.states.contains(WidgetState.pressed);
        final own = neumorphicStyleOf([
          widget.style,
          t.scrollbarStyle,
        ], thumb.states);
        return AnimatedOpacity(
          opacity: thumb.visible ? 1 : 0,
          duration: t.motion.state,
          child: Padding(
            padding:
                own.padding(Directionality.of(context)) ??
                const EdgeInsets.all(3),
            child: DecoratedBox(
              decoration: RawShapeDecoration(
                color:
                    own.backgroundColor ?? (held ? c.textSecondary : c.quiet),
                shape: neumorphicCut(
                  context,
                  own,
                  neumorphicTrack(t),
                ).copyWith(side: own.side),
                shadows: own.shadows,
              ),
            ),
          ),
        );
      },
      frameBuilder: (context, states, area) => CustomPaint(
        foregroundPainter: states.contains(WidgetState.focused)
            ? neumorphicFocusLift(t, region)
            : null,
        child: area,
      ),
      child: handed
          ? widget.child
          : PrimaryScrollController(
              controller: controller,
              scrollDirection: widget.axis,
              automaticallyInheritForPlatforms: TargetPlatform.values.toSet(),
              child: widget.child,
            ),
    );
  }
}

/// Two panes with a knob between them that shares the space. The arrow keys move it too.
///
/// ```dart
/// NeumorphicResizable(first: list, second: detail, minFirst: 240, minSecond: 320)
/// ```
class NeumorphicResizable extends StatelessWidget {
  /// Two panes, [first] and [second].
  const NeumorphicResizable({
    super.key,
    this.style,
    required this.first,
    required this.second,
    this.axis = Axis.horizontal,
    this.initialFraction = .5,
    this.minFirst = 0,
    this.minSecond = 0,
    this.onChanged,
    this.focusNode,
    this.autofocus = false,
  }) : assert(initialFraction >= 0 && initialFraction <= 1);

  /// The focus node of the knob; null creates one.
  final FocusNode? focusNode;

  /// Whether the knob takes the focus when it first appears.
  final bool autofocus;

  /// The pane at the start, or at the top.
  final Widget first;

  /// The pane at the end, or at the bottom.
  final Widget second;

  /// Whether the panes are beside or below each other.
  final Axis axis;

  /// How much of the space [first] has at the start, from 0 to 1.
  final double initialFraction;

  /// The smallest width of [first] and of [second], or their smallest heights.
  final double minFirst, minSecond;

  /// Called with how much of the space [first] has.
  final ValueChanged<double>? onChanged;

  /// The style; it overrides [NeumorphicThemeData.resizableStyle]. It is for the knob and the line between the panes;
  /// the sizes are only for the knob.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    return RawSplitView(
      first: first,
      second: second,
      axis: axis,
      initialFraction: initialFraction,
      minFirst: minFirst,
      minSecond: minSecond,
      onChanged: onChanged,
      focusNode: focusNode,
      autofocus: autofocus,
      dividerThickness: 8,
      hitExtent: 16,
      semanticLabel: NeumorphicLocalizations.of(context).resize,
      dividerBuilder: (context, states, axis) {
        final side = axis == Axis.horizontal;
        final look = neumorphicStyleOf([style, t.resizableStyle], states);
        // The groove and the knob take the style's face; its size is the knob's.
        final face = neumorphicSurfaceStyle([style, t.resizableStyle]);
        final knob = neumorphicCut(context, look, neumorphicTrack(t));
        final grip = neumorphicSizeOf(
          look,
          side ? const Size(14, 44) : const Size(44, 14),
        );
        return Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            // The groove stops short of the holder's edges, both ends round: run out to them, its end would be cut flat
            // by the card's rim.
            Padding(
              padding:
                  look.padding(Directionality.of(context)) ??
                  (side
                      ? const EdgeInsets.symmetric(vertical: 12)
                      : const EdgeInsets.symmetric(horizontal: 12)),
              child: NeumorphicSurface(
                cast: NeumorphicSurfaceLevel.groove,
                shape: knob,
                style: face,
                states: states,
                child: const SizedBox.expand(),
              ),
            ),
            OverflowBox(
              maxWidth: grip.width,
              maxHeight: grip.height,
              child: CustomPaint(
                foregroundPainter: states.contains(WidgetState.focused)
                    ? neumorphicFocusLift(t, knob)
                    : neumorphicPointerSwell(t, knob, states),
                child: SizedBox(
                  width: grip.width,
                  height: grip.height,
                  child: NeumorphicSurface(
                    cast: states.contains(WidgetState.pressed)
                        ? NeumorphicSurfaceLevel.groove
                        : NeumorphicSurfaceLevel.part,
                    shape: knob,
                    outlined: true,
                    style: face,
                    states: states,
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
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      )
      ..add(EnumProperty<Axis>('axis', axis, defaultValue: Axis.horizontal))
      ..add(
        DoubleProperty('initialFraction', initialFraction, defaultValue: .5),
      )
      ..add(DoubleProperty('minFirst', minFirst, defaultValue: 0))
      ..add(DoubleProperty('minSecond', minSecond, defaultValue: 0))
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has('onChanged', onChanged),
      );
  }
}

/// A list whose rows can be dragged into another order, by the handle at the end or, with a finger, after a long press.
/// With the keyboard, the handle has a menu to move the row.
///
/// ```dart
/// NeumorphicReorderableListView<String>(items: stops, labelOf: (s) => s, onReorder: move, itemBuilder: (context, stop) => Text(stop))
/// ```
class NeumorphicReorderableListView<T extends Object> extends StatelessWidget {
  /// A list of [items].
  const NeumorphicReorderableListView({
    super.key,
    this.style,
    required this.items,
    required this.onReorder,
    required this.labelOf,
    required this.itemBuilder,
    this.shrinkWrap = true,
  });

  /// The values of the rows.
  final List<T> items;

  /// Called when a row was moved. Take the row out at `from` first; `to` is its place after that.
  final void Function(int from, int to) onReorder;

  /// The name of a row for a screen reader.
  final String Function(T item) labelOf;

  /// The content of a row.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// Whether it is only as high as its rows, and doesn't scroll.
  final bool shrinkWrap;

  /// The style; it overrides [NeumorphicThemeData.listTileStyle].
  ///
  /// Also uses `tapTargetSize`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf([
      style,
      t.listTileStyle,
    ], NeumorphicStatesScope.of(context));
    // The lifted row takes the style's face.
    final lifted = neumorphicSurfaceStyle([style, t.listTileStyle]);
    return RawReorderableList<T>(
      items: items,
      onReorder: onReorder,
      labelOf: labelOf,
      shrinkWrap: shrinkWrap,
      proxyDecorator: (child, index, animation) => NeumorphicSurface(
        cast: NeumorphicSurfaceLevel.part,
        shape: _rowShape(t),
        outlined: true,
        style: lifted,
        child: _LiftedRow(child: child),
      ),
      itemBuilder: (context, item, r) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (r.index > 0) const _RowLine(),
          neumorphicSized(
            look,
            Row(
              children: [
                Expanded(
                  child: Padding(
                    padding:
                        look.padding(Directionality.of(context)) ??
                        const EdgeInsetsDirectional.only(
                          start: 8,
                          top: 12,
                          bottom: 12,
                        ),
                    child: DefaultTextStyle.merge(
                      style: t.textTheme.body
                          .merge(look.textStyle)
                          .copyWith(color: look.foregroundColor),
                      // The line between two rows is the list's: a list tile draws none of its own.
                      child: NeumorphicListPosition(
                        first: true,
                        child: itemBuilder(context, item),
                      ),
                    ),
                  ),
                ),
                r.buildHandle(
                  // The keyboard's focus: the grip rises off the wall, as a
                  // key does; never a line round it.
                  (context, states, grip) => TweenAnimationBuilder<double>(
                    tween: Tween(
                      end: states.contains(WidgetState.focused) ? 1 : 0,
                    ),
                    duration: t.motion.state,
                    curve: t.motion.enter,
                    child: grip,
                    builder: (context, lift, grip) => CustomPaint(
                      painter: lift == 0
                          ? null
                          : _GripLift(
                              t.colors,
                              neumorphicElevation(t, look),
                              lift,
                              t.shapes.chip,
                            ),
                      child: grip,
                    ),
                  ),
                  child: MouseRegion(
                    cursor: SystemMouseCursors.grab,
                    child: SizedBox.fromSize(
                      size:
                          look.tapTargetSize ??
                          NeumorphicChromeMetrics.targetOf(context),
                      child: neumorphicGlyph(
                        context,
                        RawGlyph.dragHandle,
                        size: look.iconSize ?? 18,
                        color: look.foregroundColor ?? t.colors.textTertiary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<T>('items', items))
      ..add(
        ObjectFlagProperty<void Function(int from, int to)>.has(
          'onReorder',
          onReorder,
        ),
      )
      ..add(ObjectFlagProperty<String Function(T item)>.has('labelOf', labelOf))
      ..add(
        ObjectFlagProperty<Widget Function(BuildContext context, T item)>.has(
          'itemBuilder',
          itemBuilder,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('shrinkWrap', shrinkWrap, defaultValue: true),
      );
  }
}

// The row that is lifted out of a [NeumorphicReorderableListView].
class _LiftedRow extends InheritedWidget {
  const _LiftedRow({required super.child});

  @override
  bool updateShouldNotify(_LiftedRow oldWidget) => false;
}

// The line above a row of a [NeumorphicReorderableListView]. It stays in the list as the row is lifted.
class _RowLine extends StatelessWidget {
  const _RowLine();

  @override
  Widget build(BuildContext context) => Visibility.maintain(
    visible: context.dependOnInheritedWidgetOfExactType<_LiftedRow>() == null,
    child: const NeumorphicEngraved(),
  );
}

/// A row that shows actions when it is swiped. A swipe all the way runs the action nearest to the edge. A screen reader
/// has the actions too.
///
/// In a card, give the card a `padding` of 8, so that the row stays clear of its round corners.
///
/// ```dart
/// NeumorphicSwipeActions(endActions: [RawSwipeAction(label: 'Delete', isDestructiveAction: true, onPressed: remove)], child: row)
/// ```
class NeumorphicSwipeActions extends StatelessWidget {
  /// [child] with [startActions] and [endActions] behind it.
  const NeumorphicSwipeActions({
    super.key,
    this.style,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
    this.initiallyOpen = false,
  });

  /// The row, such as a `NeumorphicListTile`.
  final Widget child;

  /// The actions that a swipe towards the end shows.
  final List<RawSwipeAction> startActions;

  /// The actions that a swipe towards the start shows.
  final List<RawSwipeAction> endActions;

  /// Whether the actions are visible at first, to show that the row can be swiped.
  final bool initiallyOpen;

  /// The style; it overrides [NeumorphicThemeData.swipeActionsStyle]. It is for the actions.
  ///
  /// Doesn't use `sideColor`, `side` and `iconSize`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final look = neumorphicStyleOf([
      style,
      t.swipeActionsStyle,
    ], NeumorphicStatesScope.of(context));
    final label = t.textTheme.caption
        .copyWith(fontWeight: FontWeight.w700)
        .merge(look.textStyle);
    // An action is as wide as its longest word on one line, at the reader's text size, and never under 88: at twice
    // the text a fixed 88 would break 'Delete' and 'Archive' in two.
    var extent = look.minimumSize?.width ?? 88.0;
    for (final action in [...startActions, ...endActions]) {
      final painter = TextPainter(
        text: TextSpan(text: action.label, style: label),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      extent = math.max(extent, painter.width + 2 * (12 + _edgeInset));
      painter.dispose();
    }
    extent = math.min(extent, look.maximumSize?.width ?? double.infinity);
    final fixed = look.fixedSize?.width;
    if (fixed != null && fixed.isFinite) extent = fixed;
    // Held to its own box: slid open, the row's words went on past the card it stands in, over the wall.
    return _SwipeFrame(
      child: RawSwipeActions(
        initiallyOpen: initiallyOpen,
        startActions: startActions,
        endActions: endActions,
        actionExtent: extent.ceilToDouble(),
        actionBuilder: (context, action, state) {
          // A destructive action is a plain key of the wall with ink words, the act beside it the pigment's: an ink
          // face would be ink as a body (law 5), a black slab in light mode and a silver one in dark mode. A face the
          // style fills takes the ink that reads on it.
          final own = neumorphicStyleOf([
            style,
            t.swipeActionsStyle,
          ], state.states);
          final fill =
              own.backgroundColor ??
              (action.isDestructiveAction ? null : c.pigment);
          final words =
              own.foregroundColor ??
              (fill == null ? c.text : neumorphicForegroundOn(fill, c));
          // Each action is a face of a control's corners, a little in from its neighbours and the row: the strip the
          // row uncovers is square at its ends while it slides, and a face held inside it never shows that.
          final face = neumorphicCut(
            context,
            own,
            t.shapes.corner(t.shapes.control),
          );
          // The face at the row's edge keeps the row's own inset there, so it ends where the row's words end (the
          // strip's start is the row's edge). The innermost face stands as far in from the edge the row uncovers: at
          // half a gap its shadow would run 2 pt under the row and be cut there.
          return Padding(
            padding:
                own.padding(Directionality.of(context)) ??
                EdgeInsetsDirectional.fromSTEB(
                  state.index == 0 ? _edgeInset : _bandInset,
                  _bandInset,
                  state.index == state.count - 1 ? _edgeInset : _bandInset,
                  _bandInset,
                ),
            child: CustomPaint(
              foregroundPainter: state.states.contains(WidgetState.focused)
                  ? neumorphicFocusLift(t, face, reach: .5)
                  : neumorphicPointerSwell(t, face, state.states, reach: .5),
              // A moulded face, as a filled key's is, its relief small enough to stay inside the strip: painted flat it
              // read as a slab of colour laid on the row.
              child: CustomPaint(
                painter: _ActionFace(
                  c,
                  face,
                  state.armed
                      ? Color.alphaBlend(
                          words.withValues(alpha: fill == null ? .08 : .16),
                          fill ?? c.background,
                        )
                      : fill,
                  neumorphicElevation(t, own),
                  NeumorphicFlatScope.of(context),
                ),
                // The word on the face's middle by its capitals, as a key's: centred by its line box it would stand
                // high.
                child: Center(
                  child: Opacity(
                    opacity: state.reveal.clamp(0.0, 1.0),
                    child: neumorphicLabel(
                      Text(
                        action.label,
                        maxLines: 1,
                        softWrap: false,
                        style: label.copyWith(color: words),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
        // Inset as a reorderable row is: open, what stands at the row's end keeps clear of the band it slides up to.
        // Slid aside, its words sink under the edge it passes, as a scroll's do: cut sheer there, the open row read as
        // a broken scrap of text ("p, on until eleven") rather than a row half out of view.
        child: _SinkingEdge(
          child: ColoredBox(
            color: c.background,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(
        IterableProperty<RawSwipeAction>(
          'startActions',
          startActions,
          defaultValue: const <RawSwipeAction>[],
        ),
      )
      ..add(
        IterableProperty<RawSwipeAction>(
          'endActions',
          endActions,
          defaultValue: const <RawSwipeAction>[],
        ),
      )
      ..add(
        DiagnosticsProperty<bool>(
          'initiallyOpen',
          initiallyOpen,
          defaultValue: false,
        ),
      );
  }
}

/// Half the space between two actions.
const double _bandInset = 4;

/// The space between the last action and the edge of the row.
const double _edgeInset = 8;

/// The width over which the text of a moved row fades out.
const double _sinkFade = 32;

/// The frame in which a row moves. It cuts only the sides, so that shadows above and below stay whole.
class _SwipeFrame extends SingleChildRenderObjectWidget {
  const _SwipeFrame({super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderSwipeFrame();
}

class _RenderSwipeFrame extends RenderClipRect {
  _RenderSwipeFrame()
    : super(
        clipBehavior: Clip.hardEdge,
        clipper: const NeumorphicOneAxisClipper(Axis.horizontal),
      );
}

/// Fades out the text of a row where it leaves the frame, over [_sinkFade].
class _SinkingEdge extends SingleChildRenderObjectWidget {
  const _SinkingEdge({super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderSinkingEdge();
}

class _RenderSinkingEdge extends RenderProxyBox {
  @override
  bool get alwaysNeedsCompositing => child != null;

  @override
  void paint(PaintingContext context, Offset offset) {
    RenderObject? frame = parent;
    while (frame != null && frame is! _RenderSwipeFrame) {
      frame = frame.parent;
    }
    final w = size.width;
    final dx = frame is _RenderSwipeFrame
        ? getTransformTo(frame).getTranslation().x
        : 0.0;
    if (child == null ||
        frame is! _RenderSwipeFrame ||
        dx.abs() < .5 ||
        w <= 0) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    // The frame's edge in the row's own terms: its left when the row slid left, its right when it slid right.
    final fade = math.min(_sinkFade, dx.abs());
    final edge = dx < 0 ? -dx : frame.size.width - dx;
    double at(double x) => (x / w).clamp(0.0, 1.0);
    const clear = Color(0x00000000), whole = Color(0xFF000000);
    final gradient = dx < 0
        ? RawLinearGradient(
            colors: const [clear, whole],
            stops: [at(edge), at(edge + fade)],
          )
        : RawLinearGradient(
            colors: const [whole, clear],
            stops: [at(edge - fade), at(edge)],
          );
    final mask = (layer as ShaderMaskLayer?) ?? ShaderMaskLayer();
    mask
      ..shader = gradient.createShader(Offset.zero & size)
      ..maskRect = offset & size
      ..blendMode = BlendMode.dstIn;
    layer = mask;
    context.pushLayer(mask, super.paint, offset);
  }
}

/// Draws the surface of an action in [fill].
class _ActionFace extends CustomPainter {
  _ActionFace(this.c, this.shape, this.fill, this.elevation, this.flat);
  final NeumorphicColors c;
  final OutlinedBorder shape;

  /// The colour; null uses the background's.
  final Color? fill;
  final NeumorphicReliefDepth elevation;
  final bool flat;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    neumorphicPaintRaised(
      canvas,
      shape.neumorphicPath(box),
      c,
      light: (const Offset(-2, -2), 4),
      dark: (const Offset(2, 2), 5),
      // Lit from the light at the top start and deeper away from it, as a filled key's face (pigment to its deep tone):
      // shaded toward the wall's shadow, which is lighter than ink or pigment, the faces read lit from below.
      surface: fill == null
          ? null
          : neumorphicLinearGradient(box, c.litAngle(145), [
              fill!,
              // A face of the wall (an armed destructive key) shades toward the wall's own shadow.
              fill == c.pigment
                  ? c.pigmentDk
                  : Color.lerp(fill, c.shadow, .35)!,
            ]),
      elevation: elevation,
      flat: flat,
      innerHighlight: false,
    );
  }

  @override
  bool shouldRepaint(_ActionFace o) =>
      o.c != c ||
      o.shape != shape ||
      o.fill != fill ||
      o.elevation != elevation ||
      o.flat != flat;
}

/// A tree, such as folders and their files, whose branches open and close.
///
/// ```dart
/// NeumorphicTreeView<String>(controller: places, labelOf: (place) => place, onActivate: open)
/// ```
class NeumorphicTreeView<T extends Object> extends StatelessWidget {
  /// A tree of what [controller] holds.
  const NeumorphicTreeView({
    super.key,
    this.style,
    required this.controller,
    required this.labelOf,
    this.labelBuilder,
    this.onActivate,
    this.iconOf,
    this.semanticLabel,
  });

  /// Holds the tree, what is open and what is selected. Dispose it yourself.
  final RawTreeController<T> controller;

  /// Returns the text of a row.
  final String Function(T node) labelOf;

  /// A widget for a row, in place of the text from [labelOf]. A screen reader still uses [labelOf].
  final Widget Function(BuildContext context, T node)? labelBuilder;

  /// Called when a row without children is pressed, such as to open a file, and on Enter for any row. Without it, Enter
  /// opens and closes a row.
  final ValueChanged<T>? onActivate;

  /// The icon of a row.
  final Widget? Function(T node)? iconOf;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style; it overrides [NeumorphicThemeData.treeViewStyle].
  ///
  /// Doesn't use `sideColor` and `side`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final words = NeumorphicLocalizations.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final shape = _rowShape(t);
    return RawTree<T>(
      controller: controller,
      labelOf: labelOf,
      onActivate: onActivate,
      semanticLabel: semanticLabel,
      rowBuilder: (context, item) {
        final node = item.row.node;
        final icon = iconOf?.call(node);
        final sunk = item.selected || item.states.contains(WidgetState.pressed);
        final own = neumorphicStyleOf(
          [style, t.treeViewStyle],
          {...item.states, if (item.selected) WidgetState.selected},
        );
        final cut = neumorphicCut(context, own, shape);
        final relief = neumorphicElevation(t, own);
        return Padding(
          padding: const EdgeInsets.all(3),
          child: CustomPaint(
            // The pointer's row sinks a little, as a list's row does under it; a chosen or held row is pressed in.
            painter: sunk
                ? NeumorphicPanelRowRelief(c, relief, own.backgroundColor, cut)
                : item.states.contains(WidgetState.hovered)
                ? NeumorphicPanelRowRaise(c, relief, cut)
                : null,
            foregroundPainter: item.states.contains(WidgetState.focused)
                ? neumorphicFocusLift(t, cut)
                : null,
            child: Padding(
              // The depth's indent stays; a style's padding is the row's own room.
              padding: EdgeInsetsDirectional.only(start: item.row.depth * 20.0)
                  .add(
                    own.padding(Directionality.of(context)) ??
                        const EdgeInsetsDirectional.only(start: 4, end: 8),
                  ),
              child: ConstrainedBox(
                constraints: neumorphicSizeConstraints(
                  own,
                  // A tree's row is a row of a list: it stands at the medium line, as a list tile does.
                  BoxConstraints(
                    minHeight: NeumorphicChromeMetrics.lineOf(context),
                  ),
                ),
                child: Row(
                  children: [
                    // The chevron is the pointer's: the row is the tree's one keyboard stop (Right and Left open and
                    // close it) and a screen reader's one node.
                    SizedBox.square(
                      dimension: 36,
                      child: !item.hasChildren
                          ? null
                          : ExcludeFocus(
                              child: RawButton(
                                onPressed: item.toggle,
                                semanticLabel: item.expanded
                                    ? words.collapse
                                    : words.expand,
                                excludeSemantics: true,
                                builder: (context, states, _) => CustomPaint(
                                  painter: states.contains(WidgetState.pressed)
                                      ? NeumorphicPanelRowRelief(
                                          c,
                                          t.reliefDepth,
                                          null,
                                          neumorphicHeldKey(t) ??
                                              t.shapes.circle(36),
                                        )
                                      : null,
                                  child: Center(
                                    child: AnimatedRotation(
                                      turns: item.expanded
                                          ? 0
                                          : (rtl ? .25 : -.25),
                                      duration: t.motion.state,
                                      child: neumorphicGlyph(
                                        context,
                                        RawGlyph.expand,
                                        size: own.iconSize ?? 16,
                                        color:
                                            own.foregroundColor ??
                                            c.textSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                    ),
                    if (icon != null) ...[
                      neumorphicIconSlot(
                        icon,
                        size: own.iconSize ?? 18,
                        color:
                            own.foregroundColor ??
                            (item.selected
                                ? c.pigmentTextOnTint
                                : c.textSecondary),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: neumorphicText(
                          labelBuilder?.call(context, node) ??
                              Text(labelOf(node)),
                          style: t.textTheme.body
                              .copyWith(
                                fontWeight: item.selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              )
                              .merge(own.textStyle)
                              .copyWith(color: own.foregroundColor),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<RawTreeController<T>>('controller', controller))
      ..add(ObjectFlagProperty<String Function(T node)>.has('labelOf', labelOf))
      ..add(
        ObjectFlagProperty<Widget Function(BuildContext, T)>.has(
          'labelBuilder',
          labelBuilder,
        ),
      )
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onActivate', onActivate))
      ..add(ObjectFlagProperty<Widget? Function(T node)>.has('iconOf', iconOf))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

// A grip risen for the keyboard's focus: a small square of the wall round
// its glyph lifts, its shadows a key's ([neumorphicPaintFocusLift]).
class _GripLift extends CustomPainter {
  const _GripLift(this.c, this.elevation, this.amount, this.corner);

  final NeumorphicColors c;
  final NeumorphicReliefDepth elevation;
  final double amount, corner;

  @override
  void paint(Canvas canvas, Size size) {
    final face = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: 32,
      height: 32,
    );
    neumorphicPaintFocusLift(
      canvas,
      Path()..addRRect(RRect.fromRectAndRadius(face, Radius.circular(corner))),
      c,
      amount: amount,
      reach: 0.6,
      elevation: elevation,
    );
  }

  @override
  bool shouldRepaint(_GripLift old) =>
      old.c != c ||
      old.elevation != elevation ||
      old.amount != amount ||
      old.corner != corner;
}
