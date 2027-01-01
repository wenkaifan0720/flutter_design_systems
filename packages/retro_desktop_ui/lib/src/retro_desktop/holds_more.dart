// More containers: a data table, a scroll area, resizable panes, a reorderable list, swipe actions, pull to
// refresh, a tree, a timeline, a tag and a status view. The first seven stand on ui_core's behaviour (sorting, paging,
// selection, the scroll bar, the divider's drag, reordering, the swipe, the pull, the tree's keys); the last three are
// paint. This file draws them in Retro Desktop's hand: lists in white wells, the machine's grey for headers and grips.
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart'
    show
        BoxHitTestResult,
        ContainerBoxParentData,
        ContainerRenderObjectMixin,
        RenderBoxContainerDefaultsMixin;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart'
    show
        GestureVelocityTrackerBuilder,
        MultitouchDragStrategy,
        PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:flutter/services.dart'
    show
        HardwareKeyboard,
        KeyDownEvent,
        KeyEvent,
        KeyRepeatEvent,
        KeyUpEvent,
        LogicalKeyboardKey;
import 'package:ui_core/ui_core.dart';

import 'chrome.dart';
import 'chrome_metrics.dart';
import 'component_themes.dart';
import 'controls.dart';

import 'first_row.dart';
import 'glyphs.dart';
import 'parts/face.dart';
import 'parts/common.dart';
import 'parts/layout.dart' show RetroDesktopReach, retroDesktopOwnSize;
import 'localizations.dart';
import 'pixels.dart';
import 'press.dart';
import 'tell.dart';
import 'theme.dart';
import 'wayfinding.dart';
import 'parts/caps.dart';
import 'tokens.dart';
import 'shapes.dart' show RetroDesktopScrollArrows;
import 'parts/glyph.dart';
import 'parts/words.dart';

BorderSide _rule(RetroDesktopThemeData t) => BorderSide(
  color: t.colors.divider,
  width: t.strokes.hairline == 0 ? 1 : t.strokes.hairline,
);

/// A table with sorting, checkboxes and pages, for data that a [controller] holds.
///
/// For a list of files with one that is selected, use a `RetroDesktopListTable`. For figures that are only read, use a
/// `RetroDesktopTable`.
///
/// ```dart
/// RetroDesktopDataTable<Map<String, String>>(controller: orders, cellText: (row, column) => row[column.id] ?? '')
/// ```
class RetroDesktopDataTable<R> extends StatelessWidget {
  /// A table of the rows of [controller].
  const RetroDesktopDataTable({
    super.key,
    this.style,
    required this.controller,
    required this.cellText,
    this.cellBuilder,
    this.selectable = true,
    this.detailBuilder,
    this.onActivate,
    this.selectLabel,
    this.selectAllLabel,
  });

  /// Holds the rows, the columns, the sorting, the page and what is selected. Dispose it yourself.
  final RawDataTableController<R> controller;

  /// Returns the text of a cell.
  final String Function(R row, RawDataColumn<R> column) cellText;

  /// Builds a widget for a cell. Sorting and a screen reader still take [cellText].
  final Widget Function(BuildContext context, R row, RawDataColumn<R> column)?
  cellBuilder;

  /// Whether each row has a checkbox.
  final bool selectable;

  /// Builds what a row shows below it when it is opened; null for a row that can't be opened.
  final Widget? Function(BuildContext context, R row)? detailBuilder;

  /// Called with a row on Enter, or when it is pressed if rows can't be
  /// selected.
  final ValueChanged<R>? onActivate;

  /// The name of a row's checkbox for a screen reader; null takes one in the app's language.
  final String? selectLabel;

  /// The name of the checkbox for all rows of the page, for a screen reader; null takes one in the app's language.
  final String? selectAllLabel;

  /// {@macro retro_desktop.style}
  ///
  /// Also uses `tapTargetSize`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    Widget box(Widget child) => SizedBox(
      width: math.max(40, RetroDesktopReach.least(context)),
      child: Center(child: child),
    );
    final opens = detailBuilder != null;
    final direction = Directionality.of(context);
    final opener = math.max(24.0, RetroDesktopReach.least(context));
    // A finger needs its reach on a head and on a row, with or without a box.
    final finger = BoxConstraints(
      minHeight: RetroDesktopChromeMetrics.touchOf(context)
          ? RetroDesktopReach.least(context)
          : 0,
    );
    // The first column stands close to the triangle, whose own room keeps the
    // two apart.
    EdgeInsetsDirectional across(
      RawDataColumn<R> column,
    ) => EdgeInsetsDirectional.only(
      start: opens && !selectable && identical(column, controller.columns.first)
          ? RetroDesktopSpacing.s4
          : RetroDesktopSpacing.s8,
      end: RetroDesktopSpacing.s8,
    );
    // The triangle a press opens the row by; a row with nothing inside keeps
    // its room. The row itself says whether it is open.
    Widget triangle(RawDataRowDetails<R> row) => SizedBox(
      width: opener,
      child: switch (row.toggleExpanded) {
        null => null,
        final toggle => ExcludeSemantics(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: toggle,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: Center(
                child: RetroDesktopTriangleMark(
                  row.isExpanded
                      ? AxisDirection.down
                      : direction == TextDirection.rtl
                      ? AxisDirection.left
                      : AxisDirection.right,
                  size: 10,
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
      // Open at once, as a folder in a list was.
      motion: t.motion.move,
      detailRowBuilder: (context, row, detail, animation) => SizeTransition(
        sizeFactor: animation,
        alignment: Alignment.topCenter,
        child: DecoratedBox(
          decoration: BoxDecoration(border: Border(bottom: _rule(t))),
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start:
                  opener +
                  (selectable
                      ? math.max(40, RetroDesktopReach.least(context)) +
                            RetroDesktopSpacing.s8
                      : RetroDesktopSpacing.s4),
              end: RetroDesktopSpacing.s12,
              top: RetroDesktopSpacing.s8,
              bottom: RetroDesktopSpacing.s12,
            ),
            child: SizedBox(
              width: double.infinity,
              child: DefaultTextStyle.merge(
                style: t.textTheme.body.copyWith(color: c.text),
                child: detail,
              ),
            ),
          ),
        ),
      ),
      headerRowBuilder: (context, cells) => DecoratedBox(
        decoration: BoxDecoration(
          color: c.platinumLight,
          border: Border(bottom: BorderSide(color: c.outline)),
        ),
        // The rule under the heads stands below them, not inside each head's box: inside, a sorted head's mark and
        // the rule read as one face whose middle stood 11 px below the words.
        child: Padding(
          padding: const EdgeInsets.only(bottom: RetroDesktopSpacing.px),
          child: ConstrainedBox(
            constraints: finger,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (opens) SizedBox(width: opener),
                  if (selectable)
                    box(
                      ListenableBuilder(
                        listenable: controller,
                        builder: (context, _) {
                          final all = controller.pageSelection;
                          return RetroDesktopCheckbox(
                            semanticLabel:
                                selectAllLabel ??
                                RetroDesktopLocalizations.of(context)
                                    .selectAllRows,
                            value: all == RawDataTableSelection.all
                                ? true
                                : all == RawDataTableSelection.none
                                ? false
                                : null,
                            onChanged: (_) => controller.togglePage(),
                          );
                        },
                      ),
                    ),
                  for (final cell in cells) Expanded(child: cell),
                ],
              ),
            ),
          ),
        ),
      ),
      headerBuilder: (context, column, sort, states) => RetroDesktopHighlight(
        shape: const RoundedRectangleBorder(),
        focused: states.contains(WidgetState.focused),
        inside: true,
        child: retroDesktopHeldWell(
          t,
          held: states.contains(WidgetState.pressed),
          child: Padding(
            padding: across(column).add(
              const EdgeInsets.symmetric(
                vertical: RetroDesktopSpacing.s6 + RetroDesktopSpacing.px,
              ),
            ),
            // On the head row's middle line in a head stretched to its row, whichever head stands tallest.
            child: Align(
              alignment: column.numeric
                  ? AlignmentDirectional.centerEnd
                  : AlignmentDirectional.centerStart,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: RetroDesktopCaps(
                      Text(
                        column.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.textTheme.chrome.copyWith(color: c.text),
                      ),
                    ),
                  ),
                  if (sort != null) ...[
                    const SizedBox(width: RetroDesktopSpacing.s6),
                    RetroDesktopTriangleMark(
                      sort == RawSortDirection.ascending
                          ? AxisDirection.up
                          : AxisDirection.down,
                      size: 8,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
      cellBuilder: (context, row, column) => Padding(
        padding: across(column)
            .add(const EdgeInsets.symmetric(vertical: RetroDesktopSpacing.s8)),
        child: Align(
          alignment: column.numeric
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: RetroDesktopSlotText(
            cellBuilder?.call(context, row, column) ??
                Text(cellText(row, column)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
      rowBuilder: (context, row, cells) {
        final lit = row.selected;
        return RetroDesktopHighlight(
          shape: const RoundedRectangleBorder(),
          focused: row.states.contains(WidgetState.focused),
          inside: true,
          insideColor: lit ? c.onHighlight : null,
          child: retroDesktopHeldWell(
            t,
            held: !lit && row.states.contains(WidgetState.pressed),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: lit ? c.highlight : null,
                // Open, the line comes under what is inside.
                border: row.isExpanded ? null : Border(bottom: _rule(t)),
              ),
              child: DefaultTextStyle.merge(
                style: t.textTheme.body.copyWith(
                  color: lit ? c.onHighlight : c.text,
                ),
                child: ConstrainedBox(
                  constraints: finger,
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (opens)
                          RetroDesktopLitRow(lit: lit, child: triangle(row)),
                        if (selectable)
                          box(
                            RetroDesktopCheckbox(
                              semanticLabel:
                                  selectLabel ??
                                  RetroDesktopLocalizations.of(context)
                                      .selectRow,
                              value: row.selected,
                              onChanged: (_) => row.toggle(),
                            ),
                          ),
                        for (final cell in cells) Expanded(child: cell),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        retroDesktopSunkenBox(
          style: style,
          component: RetroDesktopTheme.of(context).tableTheme,
          context,
          states: const {},
          padding: EdgeInsets.zero,
          child: table,
        ),
        ListenableBuilder(
          listenable: controller,
          builder: (context, _) => controller.pageCount <= 1
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(top: RetroDesktopSpacing.s8),
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: RetroDesktopPagination(
                      count: controller.pageCount,
                      page: controller.page,
                      onChanged: controller.goToPage,
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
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
          'cellText',
          cellText,
        ),
      )
      ..add(
        FlagProperty(
          'selectable',
          value: selectable,
          ifFalse: 'selectable: false',
        ),
      )
      ..add(
        ObjectFlagProperty<Widget? Function(BuildContext context, R row)>.has(
          'detailBuilder',
          detailBuilder,
        ),
      )
      ..add(ObjectFlagProperty<ValueChanged<R>>.has('onActivate', onActivate))
      ..add(StringProperty('selectLabel', selectLabel, defaultValue: null))
      ..add(
        StringProperty('selectAllLabel', selectAllLabel, defaultValue: null),
      );
  }
}

/// A scroll bar beside [child], shown while there is something to scroll.
///
/// ```dart
/// RetroDesktopScrollArea(controller: scroll, child: ListView(controller: scroll, children: rows))
/// ```
class RetroDesktopScrollArea extends StatelessWidget {
  /// A scroll bar for [controller].
  const RetroDesktopScrollArea({
    super.key,
    this.style,
    this.trackStyle,
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  /// {@macro retro_desktop.ownFocusNode}
  final FocusNode? focusNode;

  /// {@macro retro_desktop.autofocus}
  final bool autofocus;

  /// The scroll controller of [child]. Dispose it yourself.
  final ScrollController controller;

  /// What scrolls.
  final Widget child;

  /// Whether it scrolls up and down or sideways.
  final Axis axis;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of the thumb, over [RetroDesktopThemeData.scrollThumbTheme].
  final RetroDesktopStyle? style;

  /// The style of the track, over [RetroDesktopThemeData.scrollTrackTheme]. Uses only `backgroundColor` and `side`.
  final RetroDesktopStyle? trackStyle;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    return RawScrollArea(
      controller: controller,
      axis: axis,
      thickness: 16,
      // The period's scroll box keeps its size, as long as the floor for what drags it (24 under a pointer, 40 under a
      // finger): a thumb sized by the content grew and shrank as a lazy list built its rows.
      thumbLength: RawTapTargets.of(context).sizeOn().height,
      visibility: RawScrollbarVisibility.always,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      frameBuilder: (context, states, area) => RetroDesktopHighlight(
        shape: t.shapes.small,
        focused: states.contains(WidgetState.focused),
        child: area,
      ),
      trackBuilder: (context, thumb) {
        Color? trackSlot(
          WidgetStateProperty<Color?>? Function(RetroDesktopStyle) get,
        ) => RetroDesktopStyle.first(
          [trackStyle, t.scrollTrackTheme],
          get,
          const {},
        );
        final rule =
            RetroDesktopStyle.first(
              [trackStyle, t.scrollTrackTheme],
              (s) => s.side,
              const {},
            ) ??
            BorderSide(color: c.outline);
        final track = DecoratedBox(
          decoration: BoxDecoration(
            color:
                trackSlot((s) => s.backgroundColor) ??
                (t.chisel ? c.platinumLight : c.platinumDark),
            border: axis == Axis.vertical
                ? BorderDirectional(start: rule)
                : Border(top: rule),
          ),
        );
        if (t.scrollArrows == RetroDesktopScrollArrows.none) return track;
        return Stack(
          children: [
            Positioned.fill(child: track),
            ..._scrollArrows(t.scrollArrows, thumb.trackExtent),
          ],
        );
      },
      thumbBuilder: (context, thumb) => _alongArrows(
        t.scrollArrows,
        thumb,
        retroDesktopSurface(
          states: {
            if (thumb.states.contains(WidgetState.pressed)) WidgetState.pressed,
          },
          scale: RetroDesktopSurfaceScale.mark,
          style: style,
          gradient: LinearGradient(
            begin: axis == Axis.vertical
                ? Alignment.centerLeft
                : Alignment.topCenter,
            end: axis == Axis.vertical
                ? Alignment.centerRight
                : Alignment.bottomCenter,
            colors: [c.thumbTop, c.thumbBottom],
          ),
          component: t.scrollThumbTheme,
          padding: EdgeInsets.zero,
          child: Center(
            child: t.chisel
                ? const SizedBox.shrink()
                : retroDesktopOwnSize(
                    width: 10,
                    height: 10,
                    child: CustomPaint(painter: _Ridges(c, axis)),
                  ),
          ),
        ),
      ),
      // The bar is the area's alone: the app's scroll behaviour (the look's own, Material's, Cupertino's) builds none
      // for this view, as ui_core 1.0.1's area does itself; a scroll view inside on another controller keeps its own.
      child: ScrollConfiguration(
        behavior: _AreaScrollBehavior(
          ScrollConfiguration.of(context),
          controller,
        ),
        child: child,
      ),
    );
  }

  // The arrows' length along the track, each.
  static const double _arrow = 16;

  // The thumb drawn on the travel the arrows leave: the area lays it out on the whole track, and it moves as far
  // along the shorter run.
  Widget _alongArrows(
    RetroDesktopScrollArrows arrows,
    RawScrollbarThumbDetails thumb,
    Widget face,
  ) {
    if (arrows == RetroDesktopScrollArrows.none) return face;
    final lead = arrows == RetroDesktopScrollArrows.split ? _arrow : 0.0;
    final travel = thumb.trackExtent - thumb.thumbExtent;
    final kept = math.max(0.0, travel - 2 * _arrow);
    final at = lead + (travel <= 0 ? 0.0 : thumb.thumbOffset / travel) * kept;
    final by = at - thumb.thumbOffset;
    return Transform.translate(
      offset: axis == Axis.vertical ? Offset(0, by) : Offset(by, 0),
      child: face,
    );
  }

  // The arrows on the track: one at each end, or both at its far end. A press steps the view one line; the area's
  // keys and its screen reader actions already scroll, so the arrows stay out of the semantics tree.
  List<Widget> _scrollArrows(RetroDesktopScrollArrows arrows, double track) {
    final vertical = axis == Axis.vertical;
    Widget arrow(AxisDirection direction, double from) {
      final back =
          direction == AxisDirection.up || direction == AxisDirection.left;
      return Positioned(
        left: vertical ? 0 : from,
        top: vertical ? from : 0,
        width: vertical ? null : _arrow,
        height: vertical ? _arrow : null,
        right: vertical ? 0 : null,
        bottom: vertical ? null : 0,
        child: ExcludeSemantics(
          child: RetroDesktopPressable(
            onPressed: () {
              if (!controller.hasClients) return;
              final p = controller.position;
              controller.jumpTo(
                (p.pixels + (back ? -_line : _line)).clamp(
                  p.minScrollExtent,
                  p.maxScrollExtent,
                ),
              );
            },
            builder: (context, states) => retroDesktopSurface(
              states: states,
              scale: RetroDesktopSurfaceScale.mark,
              component: RetroDesktopTheme.of(context).scrollArrowTheme,
              padding: EdgeInsets.zero,
              child: Center(
                child: RetroDesktopTriangleMark(direction, size: 8),
              ),
            ),
          ),
        ),
      );
    }

    final (back, on) = vertical
        ? (AxisDirection.up, AxisDirection.down)
        : (AxisDirection.left, AxisDirection.right);
    return switch (arrows) {
      RetroDesktopScrollArrows.split => [
        arrow(back, 0),
        arrow(on, track - _arrow),
      ],
      RetroDesktopScrollArrows.together => [
        arrow(back, track - 2 * _arrow),
        arrow(on, track - _arrow),
      ],
      RetroDesktopScrollArrows.none => const [],
    };
  }

  // One press of an arrow: a line of the look's text.
  static const double _line = 16;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'trackStyle',
          trackStyle,
          defaultValue: null,
        ),
      );
    properties
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(DiagnosticsProperty<ScrollController>('controller', controller))
      ..add(EnumProperty<Axis>('axis', axis, defaultValue: Axis.vertical))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// Leaves out Flutter's own scroll bar.
class _AreaScrollBehavior extends ScrollBehavior {
  const _AreaScrollBehavior(this.parent, this.controller);

  final ScrollBehavior parent;
  final ScrollController controller;

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => identical(details.controller, controller)
      ? child
      : parent.buildScrollbar(context, child, details);

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => parent.buildOverscrollIndicator(context, child, details);

  @override
  TargetPlatform getPlatform(BuildContext context) =>
      parent.getPlatform(context);

  @override
  Set<PointerDeviceKind> get dragDevices => parent.dragDevices;

  @override
  MultitouchDragStrategy getMultitouchDragStrategy(BuildContext context) =>
      parent.getMultitouchDragStrategy(context);

  @override
  Set<LogicalKeyboardKey> get pointerAxisModifiers =>
      parent.pointerAxisModifiers;

  @override
  GestureVelocityTrackerBuilder velocityTrackerBuilder(BuildContext context) =>
      parent.velocityTrackerBuilder(context);

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      parent.getScrollPhysics(context);

  @override
  ScrollViewKeyboardDismissBehavior getKeyboardDismissBehavior(
    BuildContext context,
  ) => parent.getKeyboardDismissBehavior(context);

  @override
  bool shouldNotify(covariant _AreaScrollBehavior oldDelegate) =>
      !identical(controller, oldDelegate.controller) ||
      parent.runtimeType != oldDelegate.parent.runtimeType ||
      (!identical(parent, oldDelegate.parent) &&
          parent.shouldNotify(oldDelegate.parent));
}

class _Ridges extends CustomPainter {
  const _Ridges(this.c, this.axis);
  final RetroDesktopColors c;
  final Axis axis;
  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 3; i++) {
      final at = 2.0 + i * 3;
      final a = axis == Axis.vertical ? Offset(1, at) : Offset(at, 1);
      final b = axis == Axis.vertical
          ? Offset(size.width - 1, at)
          : Offset(at, size.height - 1);
      canvas.drawLine(a, b, Paint()..color = c.bevelDark);
    }
  }

  @override
  bool shouldRepaint(_Ridges old) => old.c != c || old.axis != axis;
}

/// Two panes with a bar between them that can be moved.
///
/// ```dart
/// RetroDesktopResizable(first: folders, second: files, minFirst: 160, minSecond: 240)
/// ```
class RetroDesktopResizable extends StatelessWidget {
  /// Two panes, [first] and [second].
  const RetroDesktopResizable({
    super.key,
    this.style,
    required this.first,
    required this.second,
    this.axis = Axis.horizontal,
    this.initialFraction = .5,
    this.minFirst = 0,
    this.minSecond = 0,
    this.onChanged,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  /// The focus node of the bar; null creates one.
  final FocusNode? focusNode;

  /// Whether the bar takes the focus when it first appears.
  final bool autofocus;

  /// The pane at the start, or at the top.
  final Widget first;

  /// The pane at the end, or at the bottom.
  final Widget second;

  /// Whether the panes are beside or below each other.
  final Axis axis;

  /// How much of the space [first] has at the start, from 0 to 1.
  final double initialFraction;

  /// The least width of [first], or its least height.
  final double minFirst;

  /// The least width of [second], or its least height.
  final double minSecond;

  /// Called with how much of the space [first] has.
  final ValueChanged<double>? onChanged;

  /// The name of the bar for a screen reader; null takes one in the app's language.
  final String? semanticLabel;

  /// {@macro retro_desktop.style}
  ///
  /// Doesn't use `sideColor`, `overlayColor`, `alignment`, `mouseCursor`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => retroDesktopPartStyled(
    context,
    component: const RetroDesktopStyle(),
    style: style,
    child: _bare(context),
  );

  Widget _bare(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    return RawSplitView(
      first: first,
      second: second,
      axis: axis,
      initialFraction: initialFraction,
      minFirst: minFirst,
      minSecond: minSecond,
      onChanged: onChanged,
      dividerThickness: 6,
      hitExtent: math.max(12, RetroDesktopReach.least(context)),
      semanticLabel:
          semanticLabel ??
          RawWidgetsLocalizations.of(context).splitViewHandleLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      dividerBuilder: (context, states, axis) => RetroDesktopHighlight(
        shape: const RoundedRectangleBorder(),
        focused: states.contains(WidgetState.focused),
        child: retroDesktopHeldWell(
          t,
          held: states.contains(WidgetState.pressed),
          child: DecoratedBox(
            // The bar's sides are a control's line, which dark mode lifts off
            // the graphite (light mode's is the outline's black); in dark mode the
            // bevel's shade sits too near the bar's grey, so the grip takes
            // that line too.
            decoration: BoxDecoration(
              color: c.platinum,
              border: axis == Axis.horizontal
                  ? Border.symmetric(vertical: BorderSide(color: c.control))
                  : Border.symmetric(horizontal: BorderSide(color: c.control)),
            ),
            child: Center(
              child: RotatedBox(
                quarterTurns: axis == Axis.horizontal ? 0 : 1,
                child: SizedBox(
                  width: 2,
                  height: 16,
                  child: ColoredBox(
                    color: c.brightness == Brightness.dark
                        ? c.control
                        : c.bevelDark,
                  ),
                ),
              ),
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
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(EnumProperty<Axis>('axis', axis, defaultValue: Axis.horizontal))
      ..add(
        DoubleProperty('initialFraction', initialFraction, defaultValue: .5),
      )
      ..add(DoubleProperty('minFirst', minFirst, defaultValue: 0))
      ..add(DoubleProperty('minSecond', minSecond, defaultValue: 0))
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has('onChanged', onChanged),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// A list whose rows can be dragged into another order. With a keyboard, Alt and an arrow key move a row.
///
/// ```dart
/// RetroDesktopReorderableListView<String>(items: steps, labelOf: (s) => s, itemBuilder: (context, s) => Text(s), onReorder: (from, to) {})
/// ```
class RetroDesktopReorderableListView<T extends Object> extends StatefulWidget {
  /// A list of [items].
  const RetroDesktopReorderableListView({
    super.key,
    this.style,
    required this.items,
    required this.onReorder,
    required this.labelOf,
    required this.itemBuilder,
    this.keyOf,
    this.shrinkWrap = true,
    this.gripLabel,
    this.mouseCursor,
  });

  /// The values of the rows.
  final List<T> items;

  /// Called when a row was moved. Take the row out at `from` first; `to` is its place after that.
  final void Function(int from, int to) onReorder;

  /// Returns the name of a row for a screen reader.
  final String Function(T item) labelOf;

  /// Builds a row; its handle is added at its end.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// Returns what identifies a row; null takes the value.
  final Object Function(T item)? keyOf;

  /// Whether it is only as high as its rows, and doesn't scroll.
  final bool shrinkWrap;

  /// The name of the handles for a screen reader; null takes one in the app's language.
  final String? gripLabel;

  /// The mouse pointer over a handle; null shows a hand.
  final MouseCursor? mouseCursor;

  /// {@macro retro_desktop.style}
  ///
  /// Also uses `tapTargetSize`.
  final RetroDesktopStyle? style;
  @override
  State<RetroDesktopReorderableListView<T>> createState() =>
      _ReorderableListState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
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
      ..add(ObjectFlagProperty<Object Function(T item)>.has('keyOf', keyOf))
      ..add(
        FlagProperty(
          'shrinkWrap',
          value: shrinkWrap,
          ifFalse: 'shrinkWrap: false',
        ),
      )
      ..add(StringProperty('gripLabel', gripLabel, defaultValue: null));
    properties.add(
      DiagnosticsProperty<MouseCursor>(
        'mouseCursor',
        mouseCursor,
        defaultValue: null,
      ),
    );
  }
}

class _ReorderableListState<T extends Object>
    extends State<RetroDesktopReorderableListView<T>> {
  // The list's box, and each row's by its key: where the pointer is over.
  final GlobalKey _list = GlobalKey();
  final Map<Object, GlobalKey> _rows = {};

  // The dragged row's key and size, while a drag is on.
  Object? _dragged;
  Size _grab = Size.zero;

  // Where the dragged row would land: a place from 0 (before the first row)
  // to the count (after the last), and the line's height in the list; null
  // while the pointer is off the list or the drop would change nothing.
  int? _place;
  double? _line;

  // Whether the pointer holds a row, for the outline.
  final ValueNotifier<bool> _held = ValueNotifier(false);

  // The key that put a row back, until it comes up.
  LogicalKeyboardKey? _putBackBy;

  Object _keyOf(T item) => widget.keyOf?.call(item) ?? item;

  @override
  void dispose() {
    FocusManager.instance.removeEarlyKeyEventHandler(_escape);
    _held.dispose();
    super.dispose();
  }

  void _take(Object key) {
    setState(() => _dragged = key);
    _held.value = true;
    FocusManager.instance
      ..removeEarlyKeyEventHandler(_escape)
      ..addEarlyKeyEventHandler(_escape);
  }

  // Escape puts a held row back, and only that: a window round the list stays
  // open, also while the key is held on.
  KeyEventResult _escape(KeyEvent event) {
    if (_dragged != null && _cancels(event)) {
      _putBackBy = event.logicalKey;
      _letGo();
      return KeyEventResult.handled;
    }
    if (event.logicalKey != _putBackBy) return KeyEventResult.ignored;
    if (event is KeyRepeatEvent) return KeyEventResult.handled;
    _putBackBy = null;
    if (_dragged == null) {
      FocusManager.instance.removeEarlyKeyEventHandler(_escape);
    }
    return event is KeyUpEvent
        ? KeyEventResult.handled
        : KeyEventResult.ignored;
  }

  // Escape, and Command-Period on Apple's systems.
  static bool _cancels(KeyEvent event) {
    final keys = HardwareKeyboard.instance;
    return event is KeyDownEvent &&
        (const SingleActivator(LogicalKeyboardKey.escape)
                .accepts(event, keys) ||
            switch (defaultTargetPlatform) {
              TargetPlatform.macOS ||
              TargetPlatform.iOS => const SingleActivator(
                LogicalKeyboardKey.period,
                meta: true,
              ).accepts(event, keys),
              _ => false,
            });
  }

  void _letGo() {
    _held.value = false;
    setState(() {
      _dragged = null;
      _place = null;
      _line = null;
    });
  }

  // The list's cursor, as ui_core's RawReorderableList resolves its own
  // (material_ui's ReorderableListView: grabbing while dragged, else grab).
  MouseCursor get _cursor => WidgetStateProperty.resolveAs<MouseCursor>(
    widget.mouseCursor ??
        const WidgetStateMouseCursor.fromMap(
          <WidgetStatesConstraint, MouseCursor>{
            WidgetState.dragged: SystemMouseCursors.grabbing,
            WidgetState.any: SystemMouseCursors.grab,
          },
        ),
    {WidgetState.hovered, if (_dragged != null) WidgetState.dragged},
  );

  RenderBox? _box(GlobalKey key) {
    final box = key.currentContext?.findRenderObject();
    return box is RenderBox && box.attached && box.hasSize ? box : null;
  }

  void _track(Offset pointer) {
    final list = _box(_list);
    final items = widget.items;
    final from = items.indexWhere((i) => _keyOf(i) == _dragged);
    int? place;
    double? line;
    if (list != null &&
        from >= 0 &&
        (Offset.zero & list.size)
            .inflate(24)
            .contains(list.globalToLocal(pointer))) {
      // The pointer lands below every row whose middle it has passed.
      var below = 0;
      Rect? edge;
      for (var i = 0; i < items.length; i++) {
        final row = _rows[_keyOf(items[i])];
        final box = row == null ? null : _box(row);
        if (box == null) continue;
        final at =
            list.globalToLocal(box.localToGlobal(Offset.zero)) & box.size;
        if (list.globalToLocal(pointer).dy > at.center.dy) {
          below = i + 1;
          edge = Rect.fromLTRB(at.left, at.bottom, at.right, at.bottom);
        } else if (i == below) {
          edge = Rect.fromLTRB(at.left, at.top, at.right, at.top);
        }
      }
      if (below != from && below != from + 1 && edge != null) {
        place = below;
        line = edge.top.clamp(1.0, math.max(1.0, list.size.height - 1));
      }
    }
    if (place != _place || line != _line) {
      setState(() {
        _place = place;
        _line = line;
      });
    }
  }

  void _drop() {
    if (!mounted) return;
    final items = widget.items;
    final from = items.indexWhere((i) => _keyOf(i) == _dragged);
    final place = _place;
    if (_putBackBy == null) {
      FocusManager.instance.removeEarlyKeyEventHandler(_escape);
    }
    _letGo();
    if (from < 0 || place == null) return;
    final to = place > from ? place - 1 : place;
    final label = widget.labelOf(items[from]);
    widget.onReorder(from, to);
    if (MediaQuery.maybeSupportsAnnounceOf(context) ?? false) {
      unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          RawWidgetsLocalizations.of(context)
              .reorderableListMovedMessage(label, to + 1, items.length),
          Directionality.of(context),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    final keys = {for (final item in widget.items) _keyOf(item)};
    _rows.removeWhere((key, _) => !keys.contains(key));
    final line = _line;
    final layered = RetroDesktopStyleOf([widget.style], const {});
    return retroDesktopSunkenBox(
      context,
      states: const {},
      padding: EdgeInsets.zero,
      style: widget.style,
      child: Stack(
        key: _list,
        fit: StackFit.passthrough,
        children: [
          RawReorderableList<T>(
            items: widget.items,
            onReorder: widget.onReorder,
            labelOf: widget.labelOf,
            keyOf: widget.keyOf,
            shrinkWrap: widget.shrinkWrap,
            // Only the grip starts a drag, and the drag is the look's own:
            // rows never spring aside.
            longPressToDrag: false,
            // A row is a tab stop: the keyboard reaches it, rings it, and
            // moves it with Alt and the arrows (ui_core keeps the focus in it).
            itemBuilder: (context, item, r) {
              final key = _keyOf(item);
              final row = _rows.putIfAbsent(key, GlobalKey.new);
              return _ReorderRow(
                child: DecoratedBox(
                  key: row,
                  decoration: BoxDecoration(
                    color: layered.backgroundColor ?? c.paper,
                    border: r.index < r.count - 1
                        ? Border(bottom: _rule(t))
                        : null,
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: RetroDesktopSpacing.s12,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: DefaultTextStyle.merge(
                            style: t.textTheme.body
                                .copyWith(
                                  color: layered.foregroundColor ?? c.text,
                                )
                                .merge(layered.textStyle),
                            // The line between two rows is the list's.
                            child: RetroDesktopFirstRow(
                              child: widget.itemBuilder(context, item),
                            ),
                          ),
                        ),
                        Draggable<Object>(
                          data: key,
                          hitTestBehavior: HitTestBehavior.opaque,
                          maxSimultaneousDrags:
                              _dragged == null || _dragged == key ? 1 : 0,
                          // The outline starts on the row, the pointer where
                          // it took hold.
                          dragAnchorStrategy: (draggable, context, pointer) {
                            final box = _box(row);
                            if (box == null) return Offset.zero;
                            _grab = box.size;
                            return box.globalToLocal(pointer);
                          },
                          feedback: ValueListenableBuilder(
                            valueListenable: _held,
                            builder: (_, held, _) => held
                                ? RetroDesktopPixelPaint(
                                    painter: _DragOutline(c.text),
                                    child: SizedBox.fromSize(size: _grab),
                                  )
                                : const SizedBox(),
                          ),
                          onDragStarted: () => _take(key),
                          onDragUpdate: (d) => _track(d.globalPosition),
                          onDragEnd: (_) => _drop(),
                          child: Semantics(
                            label:
                                widget.gripLabel ??
                                RetroDesktopLocalizations.of(context).reorder,
                            child: MouseRegion(
                              cursor: _cursor,
                              child: SizedBox.square(
                                dimension: RetroDesktopReach.least(context),
                                child: RetroDesktopGlyph(
                                  RawGlyph.dragHandle,
                                  size: 16,
                                  color: c.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          if (line != null)
            Positioned(
              left: 2,
              right: 2,
              top: line - 1,
              height: 2,
              child: IgnorePointer(
                child: RetroDesktopPixelPaint(painter: _Solid(c.text)),
              ),
            ),
          // While a row is dragged, the list's cursor over all of it: the
          // pointer leaves the grip at once. Letting the pointer through;
          // deferring at rest.
          Positioned.fill(
            child: MouseRegion(
              opaque: false,
              cursor: _dragged != null ? _cursor : MouseCursor.defer,
            ),
          ),
        ],
      ),
    );
  }
}

// A dragged row's outline: one pixel on, one off, the row's size, as the
// period drew whatever was being dragged.
class _DragOutline extends RetroDesktopPixelPainter {
  const _DragOutline(this.ink);
  final Color ink;

  @override
  void paint(RetroDesktopPixelGrid px, Size s) {
    for (var x = 0.0; x < s.width; x += 2) {
      px.fill(Rect.fromLTWH(x, 0, 1, 1), ink);
      px.fill(Rect.fromLTWH(x, s.height - 1, 1, 1), ink);
    }
    for (var y = 2.0; y < s.height - 1; y += 2) {
      px.fill(Rect.fromLTWH(0, y, 1, 1), ink);
      px.fill(Rect.fromLTWH(s.width - 1, y, 1, 1), ink);
    }
  }

  @override
  bool shouldRepaint(_DragOutline o) => o.ink != ink;
}

// The insertion line: solid ink, whole pixels.
class _Solid extends RetroDesktopPixelPainter {
  const _Solid(this.ink);
  final Color ink;

  @override
  void paint(RetroDesktopPixelGrid px, Size s) => px.fill(Offset.zero & s, ink);

  @override
  bool shouldRepaint(_Solid o) => o.ink != ink;
}

// One reorderable row's tab stop: the ring inside its outline (outside, it
// would cross the next row and the list's well), drawn only when the keyboard
// brought the focus.
class _ReorderRow extends StatefulWidget {
  const _ReorderRow({required this.child});
  final Widget child;

  @override
  State<_ReorderRow> createState() => _ReorderRowState();
}

class _ReorderRowState extends State<_ReorderRow> {
  bool _ring = false;

  // Whether the keyboard brought the focus, as ui_core's parts decide it: a mouse that connected first (an iPad's
  // trackpad) leaves Flutter's highlight mode traditional without telling the detector.
  late final RawFocusShown _focus = RawFocusShown(
    (on) => setState(() => _ring = on),
  );

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FocusableActionDetector(
    onFocusChange: _focus.onFocusChange,
    child: RetroDesktopHighlight(
      shape: retroDesktopItemShape(RetroDesktopTheme.of(context)),
      focused: _ring,
      inside: true,
      child: widget.child,
    ),
  );
}

/// A tree, such as folders and their files, whose branches open and close.
///
/// ```dart
/// RetroDesktopTreeView<String>(controller: tree, labelOf: (name) => name)
/// ```
class RetroDesktopTreeView<T extends Object> extends StatelessWidget {
  /// A tree of what [controller] holds.
  const RetroDesktopTreeView({
    super.key,
    this.style,
    required this.controller,
    required this.labelOf,
    this.labelBuilder,
    this.iconOf,
    this.onActivate,
    this.semanticLabel,
  });

  /// Holds the tree, what is open and what is selected. Dispose it yourself.
  final RawTreeController<T> controller;

  /// Returns the text of a row.
  final String Function(T node) labelOf;

  /// Builds a widget in place of the text of a row. A screen reader and searching by typing still take [labelOf].
  final Widget Function(BuildContext context, T node, Set<WidgetState> states)?
  labelBuilder;

  /// Returns the icon of a row; null for none.
  final Widget? Function(T node)? iconOf;

  /// Called with an item on Enter, or when one with nothing inside is pressed.
  final ValueChanged<T>? onActivate;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// {@macro retro_desktop.style}
  ///
  /// Also uses `tapTargetSize`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    return retroDesktopSunkenBox(
      style: style,
      component: t.treeTheme,
      context,
      states: const {},
      padding: const EdgeInsets.all(RetroDesktopSpacing.s2),
      child: RawTree<T>(
        controller: controller,
        labelOf: labelOf,
        onActivate: onActivate,
        semanticLabel: semanticLabel,
        rowBuilder: (context, item) {
          final lit = item.selected;
          final ink = lit ? c.onHighlight : c.text;
          final icon = iconOf?.call(item.row.node);
          return RetroDesktopHighlight(
            shape: retroDesktopItemShape(t),
            focused: item.states.contains(WidgetState.focused),
            inside: true,
            insideColor: lit ? ink : null,
            child: retroDesktopHeldWell(
              t,
              held: !lit && item.states.contains(WidgetState.pressed),
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  shape: retroDesktopItemShape(t),
                  color: lit ? c.highlight : null,
                ),
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: 4 + 18.0 * item.row.depth,
                    end: 8,
                  ),
                  child: SizedBox(
                    height: math.max(30, RetroDesktopReach.least(context)),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 18,
                          child: item.hasChildren
                              ? ExcludeSemantics(
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: item.toggle,
                                    child: Center(
                                      child: RetroDesktopTriangleMark(
                                        item.expanded
                                            ? AxisDirection.down
                                            : Directionality.of(context) ==
                                                  TextDirection.rtl
                                            ? AxisDirection.left
                                            : AxisDirection.right,
                                        // The folder list's disclosure size.
                                        size: 9,
                                      ),
                                    ),
                                  ),
                                )
                              : null,
                        ),
                        if (icon != null) ...[
                          retroDesktopGlyph(
                            icon,
                            size: MediaQuery.textScalerOf(context).scale(16),
                            color: ink,
                          ),
                          const SizedBox(width: RetroDesktopSpacing.s6),
                        ],
                        Expanded(
                          child: RetroDesktopSlotText(
                            labelBuilder?.call(context, item.row.node, {
                                  if (lit) WidgetState.selected,
                                }) ??
                                Text(labelOf(item.row.node)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.textTheme.body.copyWith(color: ink),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties
      ..add(DiagnosticsProperty<RawTreeController<T>>('controller', controller))
      ..add(ObjectFlagProperty<String Function(T node)>.has('labelOf', labelOf))
      ..add(ObjectFlagProperty<Widget? Function(T node)>.has('iconOf', iconOf))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onActivate', onActivate))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// An event of a [RetroDesktopTimeline].
@immutable
class RetroDesktopTimelineEntry {
  /// An event called [title].
  const RetroDesktopTimelineEntry(
    this.title, {
    this.time,
    this.note,
    this.done = false,
    this.current = false,
    this.mark,
  });

  /// What happens.
  final String title;

  /// When it happens, as text.
  final String? time;

  /// The text below the title.
  final String? note;

  /// Whether it has happened.
  final bool done;

  /// Whether it is happening now.
  final bool current;

  /// What is on the line in place of the square, such as a `RetroDesktopWorkMark`. It is 16 wide and high.
  final Widget? mark;
}

/// Events in their order along a line, such as those of a delivery.
///
/// ```dart
/// RetroDesktopTimeline(entries: const [RetroDesktopTimelineEntry('Ordered', time: '9:02', done: true), RetroDesktopTimelineEntry('Packed', current: true), RetroDesktopTimelineEntry('Delivered')])
/// ```
class RetroDesktopTimeline extends StatelessWidget {
  /// A line with [entries].
  const RetroDesktopTimeline({super.key, this.style, required this.entries});

  /// The events, the first one first.
  final List<RetroDesktopTimelineEntry> entries;

  /// {@macro retro_desktop.style}
  ///
  /// Doesn't use `sideColor`, `overlayColor`, `alignment`, `mouseCursor`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => retroDesktopPartStyled(
    context,
    component: RetroDesktopTheme.of(context).timelineTheme,
    style: style,
    child: _bare(context),
  );

  Widget _bare(BuildContext context) {
    final t = retroDesktopThemeHere(context);
    final c = t.colors;
    // Straight on the desk the line and an open mark are drawn on its colour.
    final onDesk = !identical(t, RetroDesktopTheme.of(context));
    final line = onDesk ? c.text : c.outline;
    final open = onDesk ? c.desktop : c.paper;
    final markSize = MediaQuery.textScalerOf(context).scale(16);
    final rail = entries.any((entry) => entry.mark != null) ? markSize : 10.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < entries.length; i++)
          MergeSemantics(
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // The mark's own width: it stands on the column's edge,
                  // the words where they were.
                  SizedBox(
                    width: rail,
                    child: Column(
                      children: [
                        SizedBox(
                          width: 1,
                          height: entries[i].mark == null ? 6 : 3,
                          child: i == 0 ? null : ColoredBox(color: line),
                        ),
                        entries[i].mark ??
                            Container(
                              width: 10,
                              height: 10,
                              decoration: ShapeDecoration(
                                color: entries[i].current
                                    ? c.highlight
                                    : entries[i].done
                                    ? c.text
                                    : open,
                                shape: t.shapes.small.copyWith(
                                  side: BorderSide(color: c.text),
                                ),
                              ),
                            ),
                        Expanded(
                          child: SizedBox(
                            width: 1,
                            child: i == entries.length - 1
                                ? null
                                : ColoredBox(color: line),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(
                    width: RetroDesktopSpacing.s12 + RetroDesktopSpacing.px,
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        bottom: RetroDesktopSpacing.s12,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _titleWithTime(
                            Text(
                              entries[i].title,
                              style:
                                  (entries[i].current
                                          ? t.textTheme.chrome
                                          : t.textTheme.body)
                                      .copyWith(
                                        color:
                                            entries[i].done ||
                                                entries[i].current
                                            ? c.text
                                            : c.textSecondary,
                                      ),
                            ),
                            entries[i].time == null
                                ? null
                                : Text(
                                    entries[i].time!,
                                    style: t.textTheme.meta,
                                  ),
                          ),
                          if (entries[i].note != null)
                            Text(entries[i].note!, style: t.textTheme.meta),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties.add(
      IterableProperty<RetroDesktopTimelineEntry>('entries', entries),
    );
  }
}

// [title], and [time] at the end of its line, or under it where it doesn't fit.
Widget _titleWithTime(Widget title, Widget? time) => time == null
    ? title
    : _TitleTime(
        title: title,
        time: time,
        gap: RetroDesktopSpacing.s8,
        drop: 0,
      );

/// A title with its time at the end of its line, or below it where there is no space.
class _TitleTime extends MultiChildRenderObjectWidget {
  _TitleTime({
    required Widget title,
    required Widget time,
    required this.gap,
    required this.drop,
  }) : super(children: [title, time]);

  /// The space between them, beside each other.
  final double gap;

  /// The space between them, below each other.
  final double drop;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTitleTime(gap, drop, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderTitleTime renderObject) {
    renderObject
      ..gap = gap
      ..drop = drop
      ..direction = Directionality.of(context);
  }
}

class _TitleTimeSlot extends ContainerBoxParentData<RenderBox> {}

class _RenderTitleTime extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TitleTimeSlot>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TitleTimeSlot> {
  _RenderTitleTime(this._gap, this._drop, this._direction);

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  double _drop;
  set drop(double value) {
    if (value == _drop) return;
    _drop = value;
    markNeedsLayout();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TitleTimeSlot) {
      child.parentData = _TitleTimeSlot();
    }
  }

  RenderBox get _first => firstChild!;
  RenderBox get _second => lastChild!;

  // Whether the second stands beside the first at [width]: while the first
  // keeps room there for its longest word.
  bool _beside(double width) =>
      _first.getMinIntrinsicWidth(double.infinity) +
          _gap +
          _second.getMaxIntrinsicWidth(double.infinity) <=
      width;

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _first.getMinIntrinsicWidth(double.infinity),
    _second.getMinIntrinsicWidth(double.infinity),
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _first.getMaxIntrinsicWidth(double.infinity) +
      _gap +
      _second.getMaxIntrinsicWidth(double.infinity);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _arrange(BoxConstraints(maxWidth: width), dry: true).size.height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _arrange(constraints, dry: true).size;

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => _arrange(constraints, dry: true, baselineOf: baseline).baseline;

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);

  @override
  void performLayout() {
    size = _arrange(constraints, dry: false).size;
  }

  // The two at [constraints], laid out and placed, or, [dry], measured: beside,
  // the second at its own width and the first in the rest; else a line each,
  // at the start; with [baselineOf], the first's baseline from the top, dry.
  ({Size size, double? baseline}) _arrange(
    BoxConstraints constraints, {
    required bool dry,
    TextBaseline? baselineOf,
  }) {
    final baseline = baselineOf ?? TextBaseline.alphabetic;
    Size lay(RenderBox child, BoxConstraints at) => dry
        ? child.getDryLayout(at)
        : (child..layout(at, parentUsesSize: true)).size;
    double? line(RenderBox child, BoxConstraints at) => dry
        ? child.getDryBaseline(at, baseline)
        : child.getDistanceToBaseline(baseline, onlyReal: true);
    final width = constraints.maxWidth;
    final bounded = width.isFinite;
    final ltr = _direction == TextDirection.ltr;
    final BoxConstraints firstAt;
    final Offset firstTo, secondTo;
    final Size box;
    if (!bounded || _beside(width)) {
      final secondAt = BoxConstraints(maxWidth: width);
      final second = lay(_second, secondAt);
      firstAt = bounded
          ? BoxConstraints.tightFor(
              width: math.max(0, width - _gap - second.width),
            )
          : const BoxConstraints();
      final first = lay(_first, firstAt);
      final double firstY, secondY;
      final tall = math.max(first.height, second.height);
      firstY = (tall - first.height) / 2;
      secondY = (tall - second.height) / 2;
      box = Size(
        bounded ? width : first.width + _gap + second.width,
        math.max(firstY + first.height, secondY + second.height),
      );
      firstTo = Offset(ltr ? 0 : box.width - first.width, firstY);
      secondTo = Offset(ltr ? box.width - second.width : 0, secondY);
    } else {
      firstAt = BoxConstraints(maxWidth: width);
      final first = lay(_first, firstAt);
      final second = lay(_second, BoxConstraints(maxWidth: width));
      box = Size(width, first.height + _drop + second.height);
      firstTo = Offset(ltr ? 0 : width - first.width, 0);
      secondTo = Offset(ltr ? 0 : width - second.width, first.height + _drop);
    }
    if (!dry) {
      (_first.parentData! as _TitleTimeSlot).offset = firstTo;
      (_second.parentData! as _TitleTimeSlot).offset = secondTo;
    }
    final firstLine = dry && baselineOf != null ? line(_first, firstAt) : null;
    return (
      size: constraints.constrain(box),
      baseline: firstLine == null ? null : firstLine + firstTo.dy,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

/// A small grey label for a category or a state, which can't be pressed.
///
/// For one that can be pressed, use a [RetroDesktopChip]. For something urgent, use a [RetroDesktopFlag].
///
/// ```dart
/// RetroDesktopTag(Text('Draft'), icon: Icon(RetroDesktopGlyphs.tag))
/// ```
class RetroDesktopTag extends StatelessWidget {
  /// A label that says [label].
  const RetroDesktopTag(this.label, {super.key, this.icon, this.style});

  /// The label.
  final Widget label;

  /// The icon before it.
  final Widget? icon;

  /// {@macro retro_desktop.style}
  ///
  /// Also uses `tapTargetSize`.
  final RetroDesktopStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    // A tag is as wide as its words wherever it is set: a column that stretches its children drew it across a card.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      // Flat in its outline, no bevel: a bevel is what a desktop drew on what presses.
      child: retroDesktopSurface(
        states: const {},
        scale: RetroDesktopSurfaceScale.mark,
        bevel: false,
        component: t.tagTheme
            .over(t.badgeTheme)
            .over(
              RetroDesktopStyle(
                backgroundColor: WidgetStatePropertyAll(c.platinumLight),
                foregroundColor: WidgetStatePropertyAll(c.text),
                textStyle: WidgetStatePropertyAll(t.textTheme.small),
              ),
            ),
        style: style,
        padding: const EdgeInsets.symmetric(
          horizontal: RetroDesktopSpacing.s6,
          vertical: RetroDesktopSpacing.px,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              // The glyph grows with the words it leads, in their ink.
              retroDesktopGlyph(
                icon,
                size: MediaQuery.textScalerOf(context).scale(12),
              ),
              const SizedBox(width: RetroDesktopSpacing.s4),
            ],
            Flexible(
              child: RetroDesktopCaps(
                RetroDesktopSlotText(
                  label,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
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
      ..add(StringProperty('label', retroDesktopPlainText(label)))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// What a [RetroDesktopStatusView] shows.
enum RetroDesktopStatus {
  /// Something is loading.
  loading,

  /// There is nothing to show yet.
  empty,

  /// Something went wrong.
  error,

  /// Something is done.
  success,
}

/// What is shown in place of a page or a panel that has nothing to show: it is loading, empty, failed or done.
///
/// ```dart
/// RetroDesktopStatusView(status: RetroDesktopStatus.error, title: Text('Could not load'), onRetry: () {})
/// ```
class RetroDesktopStatusView extends StatelessWidget {
  /// A view for [status]. Give it a [title], except for one that is loading.
  const RetroDesktopStatusView({
    super.key,
    this.style,
    required this.status,
    this.title,
    this.message,
    this.onRetry,
    this.action,
  }) : assert(
         title != null || status == RetroDesktopStatus.loading,
         'Only loading names itself; give empty, error and success a title.',
       );

  /// What it shows.
  final RetroDesktopStatus status;

  /// The title; without one, a view that is loading says so in the app's language.
  final Widget? title;

  /// The text below the title.
  final Widget? message;

  /// Called when "Try again" is pressed; null shows no such button. Only for one that failed.
  final VoidCallback? onRetry;

  /// A button below the text.
  final Widget? action;

  /// {@macro retro_desktop.style}
  ///
  /// Doesn't use `sideColor`, `overlayColor`, `alignment`, `mouseCursor`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => retroDesktopPartStyled(
    context,
    component: RetroDesktopTheme.of(context).statusTheme,
    style: style,
    child: _bare(context),
  );

  Widget _bare(BuildContext context) => switch (status) {
    RetroDesktopStatus.loading => RetroDesktopLoadingState(
      title: title,
      message: message,
      action: action,
    ),
    RetroDesktopStatus.empty => RetroDesktopEmptyState(
      title: title!,
      message: message,
      action: action,
    ),
    RetroDesktopStatus.error => RetroDesktopErrorState(
      title: title!,
      message: message,
      onRetry: onRetry,
      action: action,
    ),
    RetroDesktopStatus.success => RetroDesktopSuccessState(
      title: RetroDesktopSlotText(title!),
      message: message,
      action: action,
    ),
  };

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties
      ..add(EnumProperty<RetroDesktopStatus>('status', status))
      ..add(
        StringProperty(
          'title',
          retroDesktopPlainText(title),
          defaultValue: null,
        ),
      )
      ..add(
        StringProperty(
          'message',
          retroDesktopPlainText(message),
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onRetry', onRetry));
  }
}
