import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'badge/badge.dart';
import '../icons.dart';
import '../localizations.dart';
import '../parts/chosen.dart';
import '../parts/layer.dart';
import '../parts/measure.dart';
import '../parts/well.dart';
import '../theme.dart';
import 'button/button.dart';
import 'checkbox/checkbox.dart';
import 'feedback/spinner.dart';
import 'navigation.dart';
import 'pressable/pressable.dart';

import '../styled.dart';
import 'icon/icon.dart';
import '../parts/words.dart';
import '../parts/subtle.dart';

/// The space around the scroll bar.
const double _thumbInset = 3;

/// The width of the area for the scroll bar.
const double _barThickness = 12;

/// The size of the dots on a row's handle.
const double _gripDot = 3;

/// A table that can be sorted, with pages and rows that can be selected. It
/// scrolls sideways when the columns don't fit. For a table without this, use
/// [Fluent2Table], and for thousands of rows or cells that people change,
/// [Fluent2TableView].
///
/// ```dart
/// Fluent2DataGrid<Map<String, String>>(semanticLabel: 'Files', controller: files, cell: (row, column) => row[column.id] ?? '')
/// ```
class Fluent2DataGrid<R> extends StatelessWidget {
  /// A table with the rows of [controller].
  const Fluent2DataGrid({
    this.style,
    super.key,
    required this.controller,
    required this.cell,
    this.semanticLabel,
    this.selectable = true,
    this.onActivate,
    this.detailBuilder,
  });

  /// The rows, columns, order, page and selection. Dispose it yourself.
  final RawDataTableController<R> controller;

  /// Returns the text of a cell.
  final String Function(R row, RawDataColumn<R> column) cell;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether rows can be selected, with a checkbox at the start.
  final bool selectable;

  /// Called when the user opens a row: with Enter, or with a press when
  /// [selectable] is false.
  final ValueChanged<R>? onActivate;

  /// Builds what a row shows below it when the user opens it; null for a row
  /// without more. A null builder shows no arrows.
  final Widget? Function(BuildContext context, R row)? detailBuilder;

  /// Its style, over [Fluent2ComponentThemes.dataGrid], around the whole
  /// component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.dataGrid],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final words = Fluent2Localizations.of(context);
    final space = EdgeInsets.symmetric(horizontal: t.spacing.m);
    int flex(RawDataColumn<R> column) => column.numeric ? 2 : 3;
    Widget box(RawDataColumn<R> column, Widget child) => Expanded(
      flex: flex(column),
      child: Align(
        alignment: column.numeric
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: child,
      ),
    );
    // Rows and the tick column are targets, 40 tall (or the floor, raised
    // past it); a heading is Fluent's 32 (under a finger the floor, raised
    // past it).
    final target = Fluent2Layout.rowOf(context);
    final heading = Fluent2Layout.controlExtent(context, 32);
    // Keep headers and their sort indicators together. On a narrow screen
    // the grid scrolls as a whole, keeping the headers aligned with the rows.
    var unit = 0.0;
    var totalFlex = 0;
    for (final column in controller.columns) {
      final labelWidth = fluent2TextWidth(context, [
        column.label,
      ], t.caption1Strong);
      final width =
          labelWidth +
          space.horizontal +
          (column.sortable ? 12 + t.spacing.xs : 0);
      final fraction = flex(column);
      if (width / fraction > unit) unit = width / fraction;
      totalFlex += fraction;
    }
    // The chevrons' column, before the ticks.
    final chevrons = detailBuilder == null
        ? 0.0
        : Fluent2Layout.controlExtent(context, 32);
    final lead = chevrons + (selectable ? target : 0);
    final minWidth = (unit * totalFlex).ceilToDouble() + lead;
    Widget tick(bool? value, VoidCallback toggle, String name) => SizedBox(
      width: target,
      child: Center(
        child: Fluent2Checkbox(
          value: value,
          semanticLabel: name,
          onChanged: (_) => toggle(),
        ),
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
            LayoutBuilder(
              builder: (context, bounds) {
                final scrolls =
                    bounds.hasBoundedWidth && bounds.maxWidth < minWidth;
                final grid = RawDataTable<R>(
                  controller: controller,
                  selectable: selectable,
                  onActivate: onActivate,
                  detailBuilder: detailBuilder,
                  viewportWidth: scrolls ? bounds.maxWidth : null,
                  motion: RawMotion.timed(
                    duration: t.motion.normal,
                    curve: t.motion.decelerateMid,
                  ),
                  // What is inside starts where the first column's words do.
                  detailRowBuilder: (context, row, detail, animation) =>
                      SizeTransition(
                        sizeFactor: animation,
                        alignment: Alignment.topCenter,
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsetsDirectional.fromSTEB(
                            (scrolls ? 0 : lead) + t.spacing.m,
                            t.spacing.m,
                            t.spacing.m,
                            t.spacing.m,
                          ),
                          decoration: BoxDecoration(
                            color: c.neutralBackground2,
                            border: Border(
                              bottom: BorderSide(color: c.neutralStroke2),
                            ),
                          ),
                          child: DefaultTextStyle.merge(
                            style: t.body1.c(c.neutralForeground1),
                            child: detail,
                          ),
                        ),
                      ),
                  headerRowBuilder: (context, cells) => DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: c.neutralStroke2),
                      ),
                    ),
                    child: Row(
                      children: [
                        if (chevrons > 0) SizedBox(width: chevrons),
                        if (selectable)
                          tick(
                            switch (controller.pageSelection) {
                              RawDataTableSelection.all => true,
                              RawDataTableSelection.none => false,
                              RawDataTableSelection.some => null,
                            },
                            controller.togglePage,
                            words.selectAllRows,
                          ),
                        for (final (i, column) in controller.columns.indexed)
                          box(column, cells[i]),
                      ],
                    ),
                  ),
                  headerBuilder: (context, column, sort, states) {
                    final press = states.press;
                    return Stack(
                      fit: StackFit.passthrough,
                      children: [
                        Container(
                          constraints: BoxConstraints(minHeight: heading),
                          padding: space,
                          decoration: BoxDecoration(
                            color: press.pick(
                              c.subtleBackground,
                              fluent2SubtleStep(t, c.subtleBackgroundHover),
                              fluent2SubtleStep(t, c.subtleBackgroundPressed),
                            ),
                            borderRadius: BorderRadius.circular(t.radiusMedium),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: t.spacing.xs,
                            children: [
                              Flexible(
                                child: Text(
                                  column.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: t.caption1Strong.c(t.textSecondary),
                                ),
                              ),
                              if (sort != null)
                                Icon(
                                  sort == RawSortDirection.ascending
                                      ? Fluent2Icons.arrowUp
                                      : Fluent2Icons.arrowDown,
                                  size: 12,
                                  color: c.compoundBrandForeground1,
                                ),
                            ],
                          ),
                        ),
                        if (states.focused)
                          const Positioned.fill(
                            child: IgnorePointer(child: Fluent2FocusRing()),
                          ),
                      ],
                    );
                  },
                  cellBuilder: (context, row, column) => Padding(
                    padding: space.copyWith(
                      top: t.spacing.mNudge,
                      bottom: t.spacing.mNudge,
                    ),
                    // In the colour its row gives it.
                    child: Builder(
                      builder: (context) => Text(
                        cell(row, column),
                        style: (column.numeric ? t.body1.figuresIn(t) : t.body1)
                            .copyWith(
                              color: DefaultTextStyle.of(context).style.color,
                            ),
                        textAlign: column.numeric
                            ? TextAlign.end
                            : TextAlign.start,
                      ),
                    ),
                  ),
                  rowBuilder: (context, row, cells) {
                    final press = row.states.press;
                    final fill = row.selected
                        ? press.pick(
                            fluent2SubtleStep(t, c.subtleBackgroundSelected),
                            // Fluent's own order: lighter under the pointer,
                            // deeper under a press.
                            fluent2SubtleStep(t, c.subtleBackgroundHover),
                            fluent2SubtleStep(t, c.subtleBackgroundPressed),
                          )
                        : press.pick(
                            c.subtleBackground,
                            fluent2SubtleStep(t, c.subtleBackgroundHover),
                            fluent2SubtleStep(t, c.subtleBackgroundPressed),
                          );
                    final ink = fluent2RowInk(c, press, chosen: row.selected);
                    return Stack(
                      fit: StackFit.passthrough,
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: fill,
                            border: Border(
                              bottom: BorderSide(color: c.neutralStroke2),
                            ),
                          ),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(minHeight: target),
                            child: Row(
                              children: [
                                if (chevrons > 0)
                                  SizedBox(
                                    width: chevrons,
                                    child: switch (row.toggleExpanded) {
                                      null => null,
                                      final toggle => _RowChevron(
                                        isOpen: row.isExpanded,
                                        height: target,
                                        onTap: toggle,
                                      ),
                                    },
                                  ),
                                if (selectable)
                                  tick(
                                    row.selected,
                                    row.toggle,
                                    words.selectRow(words.row),
                                  ),
                                for (final (i, column)
                                    in controller.columns.indexed)
                                  box(
                                    column,
                                    DefaultTextStyle.merge(
                                      style: TextStyle(color: ink),
                                      child: cells[i],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        if (row.states.focused)
                          const Positioned.fill(
                            child: IgnorePointer(
                              child: Fluent2FocusRing(
                                radius: Fluent2Radius.none,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                );
                if (bounds.hasBoundedWidth && !scrolls) return grid;
                final table = SizedBox(width: minWidth, child: grid);
                if (!bounds.hasBoundedWidth) return table;
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: table,
                );
              },
            ),
            if (controller.pageCount > 1)
              Padding(
                padding: EdgeInsets.only(top: t.spacing.m),
                child: Center(
                  child: Fluent2Pagination(
                    page: controller.page + 1,
                    pages: controller.pageCount,
                    onChanged: (p) => controller.goToPage(p - 1),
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
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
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
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'selectable',
          value: selectable,
          ifFalse: 'selectable: false',
        ),
      )
      ..add(ObjectFlagProperty<ValueChanged<R>?>.has('onActivate', onActivate))
      ..add(
        ObjectFlagProperty<Widget? Function(BuildContext context, R row)>.has(
          'detailBuilder',
          detailBuilder,
        ),
      );
  }
}

// The chevron at a row's start, which turns down as the row opens. The row
// itself says whether it is open, and opens by the arrow keys.
class _RowChevron extends StatefulWidget {
  const _RowChevron({
    required this.isOpen,
    required this.height,
    required this.onTap,
  });

  final bool isOpen;
  final double height;
  final VoidCallback onTap;

  @override
  State<_RowChevron> createState() => _RowChevronState();
}

class _RowChevronState extends State<_RowChevron> {
  bool _over = false;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final turn = Directionality.of(context) == TextDirection.rtl ? -.25 : .25;
    return ExcludeSemantics(
      child: MouseRegion(
        onEnter: (_) => setState(() => _over = true),
        onExit: (_) => setState(() => _over = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: SizedBox(
            height: widget.height,
            child: Center(
              child: AnimatedRotation(
                turns: widget.isOpen ? turn : 0,
                duration: Fluent2Motion.of(context, t.motion.normal),
                curve: t.motion.easyEase,
                child: Icon(
                  _over
                      ? Fluent2Icons.chevronRight16Filled
                      : Fluent2Icons.chevronRight16,
                  size: 16,
                  color: _over || widget.isOpen
                      ? t.colors.neutralForeground1
                      : t.colors.neutralForeground3,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A scrolling area with a thin scroll bar, which hides while it isn't used.
///
/// ```dart
/// Fluent2ScrollArea(controller: scroll, child: ListView(controller: scroll, children: rows))
/// ```
class Fluent2ScrollArea extends StatelessWidget {
  /// A scrolling area around [child].
  const Fluent2ScrollArea({
    this.focusNode,
    this.autofocus = false,
    super.key,
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.semanticLabel,
    this.thumbVisibility = false,
  });

  /// The scroll controller. Give it to [child] too, and dispose it yourself.
  final ScrollController controller;

  /// The scroll view.
  final Widget child;

  /// The direction in which it scrolls.
  final Axis axis;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether the bar is always shown. It then has its own space beside [child],
  /// instead of being over it.
  final bool thumbVisibility;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final moves = Fluent2Motion.of(context, t.motion.normal);
    return RawScrollArea(
      focusNode: focusNode,
      autofocus: autofocus,
      controller: controller,
      axis: axis,
      thickness: _barThickness,
      semanticLabel: semanticLabel,
      visibility: thumbVisibility
          ? RawScrollbarVisibility.always
          : RawScrollbarVisibility.auto,
      thumbBuilder: (context, thumb) => AnimatedOpacity(
        opacity: thumb.visible ? 1 : 0,
        duration: moves,
        child: Padding(
          padding: const EdgeInsets.all(_thumbInset),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: thumb.states.pressed
                  ? c.neutralForeground3Pressed
                  : thumb.states.hovered
                  ? c.neutralForeground3Hover
                  : c.neutralStrokeAccessible,
              borderRadius: BorderRadius.circular(Fluent2Radius.circular),
            ),
          ),
        ),
      ),
      frameBuilder: (context, states, area) => Stack(
        fit: StackFit.passthrough,
        children: [
          area,
          if (states.contains(WidgetState.focused))
            const Positioned.fill(
              child: IgnorePointer(child: Fluent2FocusRing()),
            ),
        ],
      ),
      // The area's bar is the only one: the app's scroll behaviour (Fluent's,
      // Material's) draws none over it.
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: thumbVisibility
            ? Padding(
                padding: axis == Axis.vertical
                    ? const EdgeInsetsDirectional.only(end: _barThickness)
                    : const EdgeInsets.only(bottom: _barThickness),
                child: child,
              )
            : child,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ScrollController>('controller', controller))
      ..add(EnumProperty<Axis>('axis', axis, defaultValue: Axis.vertical))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'thumbVisibility',
          value: thumbVisibility,
          ifTrue: 'thumbVisibility',
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// Two areas with a line between them that the user drags to resize them.
///
/// ```dart
/// Fluent2Resizable(first: list, second: detail, minFirst: 240, minSecond: 320)
/// ```
class Fluent2Resizable extends StatelessWidget {
  /// Two areas that share the space.
  const Fluent2Resizable({
    this.focusNode,
    this.autofocus = false,
    super.key,
    required this.first,
    required this.second,
    this.axis = Axis.horizontal,
    this.initialFraction = .5,
    this.minFirst = 0,
    this.minSecond = 0,
    this.onChanged,
  });

  /// The area at the start or the top.
  final Widget first;

  /// The area at the end or the bottom.
  final Widget second;

  /// Whether they are side by side or one below the other.
  final Axis axis;

  /// The part of the space that [first] has at the beginning, from 0 to 1.
  final double initialFraction;

  /// The least width or height of [first].
  final double minFirst;

  /// The least width or height of [second].
  final double minSecond;

  /// Called with the new part of [first], from 0 to 1, while it changes.
  final ValueChanged<double>? onChanged;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    return RawSplitView(
      focusNode: focusNode,
      autofocus: autofocus,
      first: first,
      second: second,
      axis: axis,
      initialFraction: initialFraction,
      minFirst: minFirst,
      minSecond: minSecond,
      onChanged: onChanged,
      hitExtent: 16,
      semanticLabel: RawWidgetsLocalizations.of(context).splitViewHandleLabel,
      dividerBuilder: (context, states, axis) {
        final along = axis == Axis.horizontal;
        final held = states.pressed || states.contains(WidgetState.dragged);
        final over = states.hovered;
        Widget own(Size size, Widget child) => OverflowBox(
          minWidth: size.width,
          maxWidth: size.width,
          minHeight: size.height,
          maxHeight: size.height,
          child: child,
        );
        return Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            ColoredBox(
              color: held
                  ? c.compoundBrandStroke
                  : over
                  ? fluent2Step(t, c.neutralStroke1Hover)
                  : fluent2Step(t, c.neutralStroke2),
              child: const SizedBox.expand(),
            ),
            // The grip and the focus indicator keep their own size across
            // the hairline they stand on: laid out in its box they were as
            // thin as it is, and neither showed.
            own(
              Size(along ? 8 : 24, along ? 24 : 8),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: c.neutralBackground1,
                  borderRadius: BorderRadius.circular(t.radiusMedium),
                  border: Border.all(
                    color: held
                        ? c.compoundBrandStroke
                        : fluent2Step(t, c.neutralStroke1),
                  ),
                ),
              ),
            ),
            if (states.focused)
              own(
                Size(along ? 12 : 28, along ? 28 : 12),
                const IgnorePointer(child: Fluent2FocusRing()),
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
      ..add(EnumProperty<Axis>('axis', axis, defaultValue: Axis.horizontal))
      ..add(
        DoubleProperty('initialFraction', initialFraction, defaultValue: .5),
      )
      ..add(DoubleProperty('minFirst', minFirst, defaultValue: 0))
      ..add(DoubleProperty('minSecond', minSecond, defaultValue: 0))
      ..add(
        ObjectFlagProperty<ValueChanged<double>?>.has('onChanged', onChanged),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// Shows one slide at a time. The user drags, or uses the arrows and dots
/// below.
///
/// ```dart
/// Fluent2CarouselView(semanticLabel: 'Highlights', children: slides)
/// ```
class Fluent2CarouselView extends StatelessWidget {
  /// A carousel of [children].
  const Fluent2CarouselView({
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
    required this.children,
    this.semanticLabel,
    this.initialItem = 0,
    this.looping = false,
    this.autoplay,
    this.controller,
    this.onChanged,
    this.aspect = 16 / 9,
  });

  /// The slides.
  final List<Widget> children;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The index of the first slide shown.
  final int initialItem;

  /// Whether the first slide follows the last.
  final bool looping;

  /// The time until the next slide comes by itself, with a button to pause;
  /// null doesn't move by itself.
  final Duration? autoplay;

  /// Shows another slide from your code, and tells which one is shown. Dispose
  /// it yourself. With a controller, leave [initialItem] at 0; the controller
  /// has its own.
  ///
  /// ```dart
  /// Fluent2CarouselView(
  ///   controller: pager,
  ///   children: const [Text('One'), Text('Two'), Text('Three')],
  /// )
  /// ```
  final RawCarouselController? controller;

  /// Called with the index of the new slide.
  final ValueChanged<int>? onChanged;

  /// The width of a slide divided by its height.
  final double aspect;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  /// Its style, over [Fluent2ComponentThemes.carousel], around the whole
  /// component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.carousel],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final words = Fluent2Localizations.of(context);
    final n = children.length;
    // The frame holds the corner, not each slide: a slide moving past the
    // frame's edge is cut by the frame's corners, never square.
    return RawCarousel(
      focusNode: focusNode,
      autofocus: autofocus,
      itemCount: n,
      itemBuilder: (context, i) => children[i],
      initialPage: initialItem,
      loop: looping,
      autoplayInterval: autoplay,
      onPageChanged: onChanged,
      controller: controller,
      semanticLabel: semanticLabel ?? '',
      slideLabel: (i, count) =>
          RawWidgetsLocalizations.of(context).carouselSlideLabel(i, count),
      motion: RawMotion.timed(
        duration: Fluent2Motion.of(
          context,
          Fluent2Theme.of(context).motion.slow,
        ),
        curve: Curves.easeInOutCubic,
      ),
      layoutBuilder: (context, viewport, controls) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: aspect,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(
                    context.fluent2Theme.radiusMedium,
                  ),
                  child: viewport,
                ),
              ),
              if (controls.focused)
                const Positioned.fill(
                  child: IgnorePointer(child: Fluent2FocusRing()),
                ),
            ],
          ),
          if (n > 1) ...[
            const SizedBox(height: Fluent2Spacing.xs),
            Row(
              children: [
                Fluent2IconButton(
                  const Fluent2Icon(Fluent2Icons.chevronLeft),
                  semanticLabel: words.previousSlide,
                  onPressed: controls.previous,
                ),
                Expanded(
                  child: Center(
                    // The pill follows the slides frame by frame, under the
                    // finger and round a looping.
                    child: ValueListenableBuilder<double>(
                      valueListenable: controls.position,
                      builder: (context, position, _) => Fluent2PageDots(
                        count: n,
                        selectedIndex: controls.page,
                        position: position,
                        semanticLabel: RawWidgetsLocalizations.of(context)
                            .carouselSlideLabel(controls.page, n),
                        onChanged: controls.goToPage,
                      ),
                    ),
                  ),
                ),
                if (controls.togglePlay != null)
                  Fluent2IconButton(
                    Fluent2Icon(
                      controls.playing ? Fluent2Icons.pause : Fluent2Icons.play,
                    ),
                    semanticLabel: controls.playing ? words.pause : words.play,
                    onPressed: controls.togglePlay,
                  ),
                Fluent2IconButton(
                  const Fluent2Icon(Fluent2Icons.chevronRight),
                  semanticLabel: words.nextSlide,
                  onPressed: controls.next,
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
    properties.add(
      DiagnosticsProperty<RawCarouselController>(
        'controller',
        controller,
        defaultValue: null,
      ),
    );
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(IntProperty('initialItem', initialItem, defaultValue: 0))
      ..add(FlagProperty('looping', value: looping, ifTrue: 'looping'))
      ..add(
        DiagnosticsProperty<Duration>('autoplay', autoplay, defaultValue: null),
      )
      ..add(ObjectFlagProperty<ValueChanged<int>?>.has('onChanged', onChanged))
      ..add(DoubleProperty('aspect', aspect, defaultValue: 16 / 9))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// A list whose rows the user moves by a handle at the end of each.
///
/// ```dart
/// Fluent2ReorderableListView<String>(items: tasks, onReorder: move, labelOf: (t) => t, itemBuilder: (context, t) => Text(t))
/// ```
class Fluent2ReorderableListView<T extends Object> extends StatelessWidget {
  /// A list of [items].
  const Fluent2ReorderableListView({
    super.key,
    required this.items,
    required this.onReorder,
    required this.labelOf,
    required this.itemBuilder,
    this.shrinkWrap = false,
  });

  /// The items, in order.
  final List<T> items;

  /// Called when a row was moved: take the item out at `from` and insert it at
  /// `to` in your list.
  final void Function(int from, int to) onReorder;

  /// Returns the name of a row, for a screen reader.
  final String Function(T item) labelOf;

  /// Builds the content of a row.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// Whether the list is only as tall as its rows.
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    return RawReorderableList<T>(
      items: items,
      onReorder: onReorder,
      labelOf: labelOf,
      shrinkWrap: shrinkWrap,
      proxyDecorator: (child, index, animation) => DecoratedBox(
        decoration: RawBoxDecoration(
          color: c.neutralBackground1,
          borderRadius: BorderRadius.circular(t.radiusMedium),
          border: t.shadows.shadow16.isEmpty
              ? Border.all(color: c.neutralStroke1)
              : null,
          boxShadow: t.shadows.shadow16,
        ),
        child: child,
      ),
      itemBuilder: (context, item, r) => DecoratedBox(
        decoration: BoxDecoration(
          border: r.index > 0
              ? Border(top: BorderSide(color: c.neutralStroke2))
              : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: t.spacing.m,
                  vertical: t.spacing.mNudge,
                ),
                child: DefaultTextStyle.merge(
                  style: t.body1,
                  child: itemBuilder(context, item),
                ),
              ),
            ),
            // The grip is the row's second Tab stop: Fluent's focus
            // indicator stands round it while the keyboard holds it.
            r.buildHandle(
              (context, states, _) => Stack(
                fit: StackFit.passthrough,
                children: [
                  const _Grip(),
                  if (states.contains(WidgetState.focused))
                    Positioned.fill(
                      child: Padding(
                        padding: EdgeInsets.all(t.spacing.xs),
                        child: const IgnorePointer(child: Fluent2FocusRing()),
                      ),
                    ),
                ],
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
      ..add(ObjectFlagProperty<String Function(T item)>.has('labelOf', labelOf))
      ..add(
        ObjectFlagProperty<Widget Function(BuildContext context, T item)>.has(
          'itemBuilder',
          itemBuilder,
        ),
      )
      ..add(
        FlagProperty('shrinkWrap', value: shrinkWrap, ifTrue: 'shrinkWrap'),
      );
  }
}

class _Grip extends StatelessWidget {
  const _Grip();

  @override
  Widget build(BuildContext context) {
    final ink = context.fluent2Theme.colors.neutralForeground3;
    Widget dot() => Container(
      width: _gripDot,
      height: _gripDot,
      decoration: BoxDecoration(shape: BoxShape.circle, color: ink),
    );
    final side = Fluent2Layout.rowOf(context);
    return SizedBox(
      width: side,
      height: side,
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: _gripDot,
          children: [
            for (var c = 0; c < 2; c++)
              Column(
                mainAxisSize: MainAxisSize.min,
                spacing: _gripDot,
                children: [for (var r = 0; r < 3; r++) dot()],
              ),
          ],
        ),
      ),
    );
  }
}

/// Reloads a list when the user pulls it down from the top.
///
/// ```dart
/// Fluent2RefreshIndicator(onRefresh: reload, child: ListView(children: rows))
/// ```
class Fluent2RefreshIndicator extends StatelessWidget {
  /// Pull to refresh for [child].
  const Fluent2RefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  /// Called when the user has pulled far enough. The spinner turns until the
  /// future completes.
  final Future<void> Function() onRefresh;

  /// The list.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    return RawRefreshIndicator(
      onRefresh: onRefresh,
      refreshLabel: RawWidgetsLocalizations.of(context).refreshLabel,
      refreshingMessage: RawWidgetsLocalizations.of(context).refreshingMessage,
      doneMessage: RawWidgetsLocalizations.of(context).refreshedMessage,
      indicatorBuilder: (context, s) => DecoratedBox(
        decoration: BoxDecoration(
          color: Fluent2Layer.backgroundOf(context),
          border: Border(
            bottom: BorderSide(color: fluent2Step(t, t.colors.neutralStroke2)),
          ),
        ),
        // It grows with the pull, whole: in less than its height it would be
        // pressed flat.
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Opacity(
              opacity: s.mode == RawRefreshIndicatorMode.inactive
                  ? 0
                  : s.progress.clamp(0.0, 1.0),
              child: Fluent2Spinner(
                size: Fluent2SpinnerSize.extraSmall,
                value: switch (s.mode) {
                  RawRefreshIndicatorMode.refresh => null,
                  RawRefreshIndicatorMode.done => 1,
                  _ => s.progress.clamp(0.0, 1.0),
                },
              ),
            ),
          ),
        ),
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      ObjectFlagProperty<Future<void> Function()>.has('onRefresh', onRefresh),
    );
  }
}

/// An event of a [Fluent2Timeline].
///
/// ```dart
/// Fluent2TimelineEntry(title: 'Approved', time: Text('2:30 PM'), body: Text('By Sam'))
/// ```
@immutable
class Fluent2TimelineEntry {
  /// An event with [title].
  const Fluent2TimelineEntry({
    this.titleWidget,
    required this.title,
    this.time,
    this.body,
    this.icon,
    this.tone,
    this.mark,
  });

  /// What happened.
  final String title;

  /// Shown instead of [title].
  final Widget? titleWidget;

  /// When it happened.
  final Widget? time;

  /// More about it, below the title.
  final Widget? body;

  /// The icon; when null, the one for [tone].
  final Widget? icon;

  /// The kind of event, for the colour and the icon; grey when null.
  final Fluent2Tone? tone;

  /// Shown instead of the round icon, such as a [Fluent2StatusGlyph.work].
  final Widget? mark;
}

/// Events one below the other, such as the history of a file.
///
/// ```dart
/// Fluent2Timeline(entries: const [Fluent2TimelineEntry(title: 'Created', time: Text('Monday'))])
/// ```
class Fluent2Timeline extends StatelessWidget {
  /// A list of [entries].
  const Fluent2Timeline({this.style, super.key, required this.entries});

  /// The events, in order.
  final List<Fluent2TimelineEntry> entries;

  /// Its style, over [Fluent2ComponentThemes.listGroup], around the whole
  /// component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.listGroup],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    // A mark grows with the text and takes the room it grew by.
    final side = !entries.any((e) => e.mark != null)
        ? 32.0
        : 12 +
              MediaQuery.textScalerOf(context)
                  .scale(Fluent2StatusGlyphSize.medium.side);
    Widget lead(Fluent2TimelineEntry e) => ConstrainedBox(
      constraints: BoxConstraints(minWidth: side, minHeight: side),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: e.mark ?? ExcludeSemantics(child: _disc(t, e)),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: t.spacing.l,
      children: [
        for (final e in entries)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: t.spacing.m,
            children: [
              lead(e),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(top: t.spacing.sNudge),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    spacing: t.spacing.xxs,
                    children: [
                      // The time stands at the row's end while the words
                      // leave it room, and goes under them when they don't
                      // (larger text, a narrow column): a word never breaks.
                      Wrap(
                        spacing: t.spacing.s,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          fluent2Text(
                            e.titleWidget ?? Text(e.title),
                            style: t.body1Strong,
                          ),
                          if (e.time != null)
                            fluent2Text(
                              e.time!,
                              style: t.caption1.c(t.textTertiary),
                            ),
                        ],
                      ),
                      if (e.body != null)
                        fluent2Text(e.body!, style: t.body1.c(t.textSecondary)),
                    ],
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _disc(Fluent2ThemeData t, Fluent2TimelineEntry e) => Container(
    width: 32,
    height: 32,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: e.tone == null ? fluent2Well(t) : t.tone(e.tone!).tint,
      // A tone's tint wears its edge, as a message bar's and
      // a tint badge's do: the tint alone all but vanishes on
      // the brand-tinted page.
      border: e.tone == null ? null : Border.all(color: t.tone(e.tone!).border),
    ),
    // A status glyph is filled, as a message bar's is; any
    // other glyph keeps its outline at rest (a glyph fills in
    // only under the pointer or while chosen).
    child: fluent2IconSlot(
      e.icon ?? Fluent2Icon(_glyphOf(e.tone)),
      size: 16,
      color: e.tone == null
          ? t.colors.neutralForeground2
          : t.tone(e.tone!).foreground,
      active: e.tone != null,
    ),
  );

  static IconData _glyphOf(Fluent2Tone? tone) => switch (tone) {
    Fluent2Tone.success => Fluent2Icons.checkmarkCircle,
    Fluent2Tone.warning => Fluent2Icons.warning,
    Fluent2Tone.danger || Fluent2Tone.severe => Fluent2Icons.errorCircle,
    Fluent2Tone.informative => Fluent2Icons.info,
    _ => Fluent2Icons.history,
  };

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties.add(IterableProperty<Fluent2TimelineEntry>('entries', entries));
  }
}
