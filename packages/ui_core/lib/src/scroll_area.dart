/// A scroll area, headless: a scroll view with a scrollbar its builders paint.
/// The thumb drags, a press on the track pages toward it, and the area is a
/// tab stop the arrows, Page Up and Down, Home and End scroll.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'focus_shown.dart';
import 'motion.dart';

/// When a [RawScrollArea]'s scrollbar shows.
///
/// {@category Layout}
enum RawScrollbarVisibility {
  /// While it scrolls, and while a pointer is over the scrollbar.
  auto,

  /// Always, while there is anything to scroll.
  always,

  /// Never (the area still scrolls by keyboard).
  never,
}

/// A scrollbar's geometry and state, for the thumb and track builders to
/// paint.
///
/// {@category Layout}
@immutable
class RawScrollbarThumbDetails {
  /// The scrollbar's state; the area makes it.
  const RawScrollbarThumbDetails({
    required this.axis,
    required this.trackExtent,
    required this.thumbExtent,
    required this.thumbOffset,
    required this.visible,
    required this.states,
  });

  /// Which way it runs.
  final Axis axis;

  /// The track's length.
  final double trackExtent;

  /// The thumb's length.
  final double thumbExtent;

  /// The thumb's distance from the track's start.
  final double thumbOffset;

  /// Whether the builder should show it (fade it out when false).
  final bool visible;

  /// [WidgetState.hovered] while a pointer is over it,
  /// [WidgetState.dragged] (and [WidgetState.pressed]) while the thumb is
  /// dragged.
  final Set<WidgetState> states;
}

/// Paints a scrollbar's thumb or track.
///
/// {@category Layout}
typedef RawScrollbarThumbBuilder = Widget Function(
  BuildContext context,
  RawScrollbarThumbDetails thumb,
);

/// Paints around a [RawScrollArea] ([area]), from its states:
/// [WidgetState.focused] while the keyboard is on it.
///
/// {@category Layout}
typedef RawScrollAreaFrameBuilder = Widget Function(
  BuildContext context,
  Set<WidgetState> states,
  Widget area,
);

/// [child], a scroll view on [controller], with a scrollbar from
/// [thumbBuilder] (and [trackBuilder]) on its end edge (or bottom).
///
/// The area turns off the app's own scrollbar for its scroll view (the one on
/// [controller]); a scroll view nested in [child] keeps it.
///
/// ```dart
/// RawScrollArea(
///   controller: controller,
///   thumbBuilder: (context, thumb) =>
///       const ColoredBox(color: Color(0x66000000)),
///   child: SingleChildScrollView(
///     controller: controller,
///     child: const Text('Terms'),
///   ),
/// )
/// ```
///
/// {@category Layout}
class RawScrollArea extends StatefulWidget {
  /// A scroll area around [child], which scrolls on [controller].
  const RawScrollArea({
    super.key,
    required this.controller,
    required this.thumbBuilder,
    required this.child,
    this.trackBuilder,
    this.axis = Axis.vertical,
    this.thickness = 12,
    this.minThumbLength = 24,
    this.thumbLength,
    this.visibility = RawScrollbarVisibility.auto,
    this.timeToFade = const Duration(milliseconds: 1200),
    this.focusable = true,
    this.focusNode,
    this.autofocus = false,
    this.step = 48,
    this.semanticLabel,
    this.frameBuilder,
  }) : assert(thickness > 0),
       assert(minThumbLength >= 0),
       assert(step > 0),
       assert(thumbLength == null || thumbLength >= 0);

  /// The controller [child] scrolls on: give [child] the same one. The
  /// caller makes it, keeps it across rebuilds and disposes it.
  final ScrollController controller;

  /// Paints the thumb.
  final RawScrollbarThumbBuilder thumbBuilder;

  /// Paints the track; null: none.
  final RawScrollbarThumbBuilder? trackBuilder;

  /// The scroll view.
  final Widget child;

  /// The scroll view's axis.
  final Axis axis;

  /// The scrollbar's breadth (its pointer target too).
  final double thickness;

  /// The thumb's least length.
  final double minThumbLength;

  /// The thumb's length, whatever the content's (no longer than the track);
  /// null: in proportion to the view's share of the content, at least
  /// [minThumbLength].
  ///
  /// A fixed thumb (a box that slides, as a desktop of the nineties drew
  /// it) keeps its size over a lazy list, whose content's length is an
  /// estimate that changes as rows build: a proportional thumb grows and
  /// shrinks as the list scrolls.
  final double? thumbLength;

  /// When the scrollbar shows.
  final RawScrollbarVisibility visibility;

  /// How long it stays after scrolling stops ([RawScrollbarVisibility.auto]).
  final Duration timeToFade;

  /// Whether the area is a tab stop that scrolls by keyboard (on for a
  /// region with nothing focusable in it).
  final bool focusable;

  /// The area's focus.
  ///
  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Whether the area takes focus when it first appears (with [focusable]).
  final bool autofocus;

  /// How far an arrow key scrolls.
  final double step;

  /// What a screen reader calls the area.
  final String? semanticLabel;

  /// Paints around the area, its states [WidgetState.focused] while the
  /// keyboard is on it (its focus ring); null: nothing.
  final RawScrollAreaFrameBuilder? frameBuilder;

  @override
  State<RawScrollArea> createState() => _RawScrollAreaState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ScrollController>('controller', controller))
      ..add(
        ObjectFlagProperty<RawScrollbarThumbBuilder>.has(
          'thumbBuilder',
          thumbBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<RawScrollbarThumbBuilder>.has(
          'trackBuilder',
          trackBuilder,
        ),
      )
      ..add(EnumProperty<Axis>('axis', axis, defaultValue: Axis.vertical))
      ..add(DoubleProperty('thickness', thickness, defaultValue: 12))
      ..add(DoubleProperty('minThumbLength', minThumbLength, defaultValue: 24))
      ..add(DoubleProperty('thumbLength', thumbLength, defaultValue: null))
      ..add(
        EnumProperty<RawScrollbarVisibility>(
          'visibility',
          visibility,
          defaultValue: RawScrollbarVisibility.auto,
        ),
      )
      ..add(
        DiagnosticsProperty<Duration>(
          'timeToFade',
          timeToFade,
          defaultValue: const Duration(milliseconds: 1200),
        ),
      )
      ..add(
        FlagProperty(
          'focusable',
          value: focusable,
          ifFalse: 'focusable: false',
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      )
      ..add(DoubleProperty('step', step, defaultValue: 48))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<RawScrollAreaFrameBuilder>.has(
          'frameBuilder',
          frameBuilder,
        ),
      );
  }
}

class _RawScrollAreaState extends State<RawScrollArea> {
  bool _scrolling = false;
  bool _hovered = false;
  bool _dragging = false;
  // The area's focus, shown as a browser's :focus-visible shows it. Made
  // with the area, not at its first focus: it hears which input came last
  // from then on, the key that brings the focus too.
  bool _focused = false;
  late final RawFocusShown _focus;
  Timer? _hide;

  ScrollPosition? get _position =>
      widget.controller.hasClients ? widget.controller.position : null;

  @override
  void initState() {
    super.initState();
    _focus = RawFocusShown((on) => setState(() => _focused = on));
  }

  @override
  void dispose() {
    _hide?.cancel();
    _focus.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != widget.axis) return false;
    if (n is ScrollStartNotification || n is ScrollUpdateNotification) {
      _hide?.cancel();
      if (!_scrolling) setState(() => _scrolling = true);
    } else if (n is ScrollEndNotification) {
      _hide?.cancel();
      _hide = Timer(widget.timeToFade, () {
        if (mounted) setState(() => _scrolling = false);
      });
    }
    return false;
  }

  void _to(double pixels, {bool animate = true}) {
    final p = _position;
    if (p == null) return;
    final target = pixels.clamp(p.minScrollExtent, p.maxScrollExtent);
    if (!animate || rawReduceMotionOf(context)) {
      p.jumpTo(target);
    } else {
      p.animateTo(
        target,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
      );
    }
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    final p = _position;
    if (!node.hasPrimaryFocus || p == null) return KeyEventResult.ignored;
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final vertical = widget.axis == Axis.vertical;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final key = event.logicalKey;
    final page = p.viewportDimension * 0.8;
    double? to;
    if (key == (vertical ? LogicalKeyboardKey.arrowDown : _next(rtl))) {
      to = p.pixels + widget.step;
    } else if (key == (vertical ? LogicalKeyboardKey.arrowUp : _back(rtl))) {
      to = p.pixels - widget.step;
    } else if (key == LogicalKeyboardKey.pageDown) {
      to = p.pixels + page;
    } else if (key == LogicalKeyboardKey.pageUp) {
      to = p.pixels - page;
    } else if (key == LogicalKeyboardKey.home) {
      to = p.minScrollExtent;
    } else if (key == LogicalKeyboardKey.end) {
      to = p.maxScrollExtent;
    }
    if (to == null) return KeyEventResult.ignored;
    _to(to, animate: event is KeyDownEvent);
    return KeyEventResult.handled;
  }

  static LogicalKeyboardKey _next(bool rtl) =>
      rtl ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight;
  static LogicalKeyboardKey _back(bool rtl) =>
      rtl ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft;

  Widget _bar(BuildContext context, BoxConstraints box) {
    final p = _position;
    final vertical = widget.axis == Axis.vertical;
    final track = vertical ? box.maxHeight : box.maxWidth;
    if (p == null || !p.hasContentDimensions || p.maxScrollExtent <= 0) {
      return const SizedBox.shrink();
    }
    final content = p.maxScrollExtent - p.minScrollExtent + p.viewportDimension;
    final thumb = switch (widget.thumbLength) {
      final fixed? => fixed.clamp(0.0, track),
      null => (track * p.viewportDimension / content).clamp(
        widget.minThumbLength.clamp(0.0, track),
        track,
      ),
    };
    final range = p.maxScrollExtent - p.minScrollExtent;
    final along = ((p.pixels - p.minScrollExtent) / range).clamp(0.0, 1.0);
    final offset = (track - thumb) * along;
    final visible = switch (widget.visibility) {
      RawScrollbarVisibility.always => true,
      RawScrollbarVisibility.never => false,
      RawScrollbarVisibility.auto => _scrolling || _hovered || _dragging,
    };
    final info = RawScrollbarThumbDetails(
      axis: widget.axis,
      trackExtent: track,
      thumbExtent: thumb,
      thumbOffset: offset,
      visible: visible,
      states: {
        if (_hovered) WidgetState.hovered,
        if (_dragging) ...{WidgetState.pressed, WidgetState.dragged},
      },
    );
    // Pointer pixels to scroll pixels while dragging the thumb.
    final ratio = track - thumb <= 0 ? 0.0 : range / (track - thumb);
    void drag(DragUpdateDetails d) {
      final delta = d.primaryDelta ?? 0;
      _to(p.pixels + delta * ratio, animate: false);
    }

    // The bar is the pointer's: the scroll view under it carries the scroll
    // actions and the area its name, so neither the thumb's drag nor the
    // track's page press adds a node of its own.
    final thumbBox = GestureDetector(
      excludeFromSemantics: true,
      onVerticalDragStart: vertical
          ? (_) => setState(() => _dragging = true)
          : null,
      onVerticalDragUpdate: vertical ? drag : null,
      onVerticalDragEnd: vertical
          ? (_) => setState(() => _dragging = false)
          : null,
      onHorizontalDragStart: vertical
          ? null
          : (_) => setState(() => _dragging = true),
      onHorizontalDragUpdate: vertical ? null : drag,
      onHorizontalDragEnd: vertical
          ? null
          : (_) => setState(() => _dragging = false),
      child: widget.thumbBuilder(context, info),
    );
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapUp: (d) {
          final at = vertical ? d.localPosition.dy : d.localPosition.dx;
          final page = p.viewportDimension * 0.8;
          if (at < offset) _to(p.pixels - page);
          if (at > offset + thumb) _to(p.pixels + page);
        },
        child: Stack(
          children: [
            if (widget.trackBuilder != null)
              Positioned.fill(child: widget.trackBuilder!(context, info)),
            Positioned(
              top: vertical ? offset : 0,
              bottom: vertical ? track - offset - thumb : 0,
              left: vertical ? 0 : offset,
              right: vertical ? 0 : track - offset - thumb,
              child: thumbBox,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vertical = widget.axis == Axis.vertical;
    final bar = ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) => LayoutBuilder(builder: _bar),
    );
    final area = Stack(
      children: [
        Positioned.fill(
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: NotificationListener<ScrollMetricsNotification>(
              onNotification: (_) {
                setState(() {});
                return false;
              },
              child: ScrollConfiguration(
                behavior: _AreaScrollBehavior(
                  ScrollConfiguration.of(context),
                  widget.controller,
                ),
                child: widget.child,
              ),
            ),
          ),
        ),
        if (vertical)
          PositionedDirectional(
            top: 0,
            bottom: 0,
            end: 0,
            width: widget.thickness,
            child: bar,
          )
        else
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: widget.thickness,
            child: bar,
          ),
      ],
    );
    return Semantics(
      container: widget.semanticLabel != null,
      label: widget.semanticLabel,
      child: Focus(
        focusNode: widget.focusNode,
        autofocus: widget.autofocus && widget.focusable,
        canRequestFocus: widget.focusable,
        skipTraversal: !widget.focusable,
        // The named area says it is a tab stop, and when it has the focus.
        includeSemantics: widget.focusable,
        onKeyEvent: _key,
        onFocusChange: _focus.onFocusChange,
        child: Builder(
          builder: (context) =>
              widget.frameBuilder?.call(context, {
                if (_focused) WidgetState.focused,
              }, area) ??
              area,
        ),
      ),
    );
  }
}

// The app's scroll behaviour less its scrollbar on the area's own scroll view,
// whose bar the area paints: on desktop the app's behaviour adds one of its
// own (Material's Scrollbar, CupertinoScrollbar, or the RawScrollbar of a bare
// WidgetsApp), which would draw over the look's. A scroll view nested in the
// area, on another controller, keeps the app's bar; overscroll, drag devices,
// physics and the rest stay the app's.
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
