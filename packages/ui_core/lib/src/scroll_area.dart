/// A scroll view with a scrollbar that you draw.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'focus_shown.dart';
import 'internal/drags.dart' show controlDragDevices;
import 'internal/key_owner.dart';
import 'motion.dart';

/// When the scrollbar of a [RawScrollArea] shows.
///
/// {@category Layout}
enum RawScrollbarVisibility {
  /// While it scrolls, and while a pointer is over the scrollbar.
  auto,

  /// Always, when there is something to scroll.
  always,

  /// Never. The content can still be scrolled.
  never,
}

/// What you get to draw the thumb or the track of a scrollbar.
///
/// {@category Layout}
@immutable
class RawScrollbarThumbDetails {
  /// Made by the scroll area.
  const RawScrollbarThumbDetails({
    required this.axis,
    required this.trackExtent,
    required this.thumbExtent,
    required this.thumbOffset,
    required this.visible,
    required this.states,
  });

  /// The direction of the scrollbar.
  final Axis axis;

  /// The length of the track.
  final double trackExtent;

  /// The length of the thumb.
  final double thumbExtent;

  /// The distance of the thumb from the start of the track.
  final double thumbOffset;

  /// Whether to show it; fade it out when this is false.
  final bool visible;

  /// The scrollbar's states: [WidgetState.hovered], and [WidgetState.dragged]
  /// with [WidgetState.pressed] while the thumb is dragged.
  final Set<WidgetState> states;
}

/// Builds the thumb or the track of a scrollbar.
///
/// {@category Layout}
typedef RawScrollbarThumbBuilder = Widget Function(
  BuildContext context,
  RawScrollbarThumbDetails thumb,
);

/// Builds what is round the scroll view [area], such as a focus ring for
/// [WidgetState.focused].
///
/// {@category Layout}
typedef RawScrollAreaFrameBuilder = Widget Function(
  BuildContext context,
  Set<WidgetState> states,
  Widget area,
);

/// Gives the scroll view in [child] a scrollbar that [thumbBuilder] draws, in
/// place of the app's.
///
/// Give the same [controller] to the scroll view. Tab reaches the area, and the
/// arrow keys, Page Up, Page Down, Home and End scroll it ([focusable]).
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
  /// A scroll view [child] with a scrollbar.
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

  /// The scroll controller, which you dispose. Give it to the scroll view in
  /// [child] too.
  final ScrollController controller;

  /// Builds the thumb.
  final RawScrollbarThumbBuilder thumbBuilder;

  /// Builds the track; null for none.
  final RawScrollbarThumbBuilder? trackBuilder;

  /// The scroll view.
  final Widget child;

  /// The direction in which it scrolls.
  final Axis axis;

  /// The width of the scrollbar, and of the area where a pointer can grab it.
  final double thickness;

  /// The smallest length of the thumb.
  final double minThumbLength;

  /// The length of the thumb; null shows how much of the content is in view,
  /// but at least [minThumbLength].
  ///
  /// Set it for a long list that builds its rows as it scrolls, where the thumb
  /// would change its length all the time.
  final double? thumbLength;

  /// When the scrollbar shows.
  final RawScrollbarVisibility visibility;

  /// How long it stays after scrolling, with [RawScrollbarVisibility.auto].
  final Duration timeToFade;

  /// Whether Tab reaches the area, so that the keyboard can scroll it. It is
  /// needed when nothing inside takes the focus.
  final bool focusable;

  /// The focus node.
  ///
  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears. Needs [focusable].
  final bool autofocus;

  /// How far an arrow key scrolls.
  final double step;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Builds what is round the scroll view, such as a focus ring; null for
  /// nothing.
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
  FocusNode? _own;

  FocusNode get _node =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'RawScrollArea'));

  // What is in the area shows its own focus.
  void _focusMoved() => _focus.onFocusChange(_node.hasPrimaryFocus);
  Timer? _hide;
  // Two fingers on a trackpad that scroll with the pointer on the bar.
  Drag? _fingers;

  ScrollPosition? get _position =>
      widget.controller.hasClients ? widget.controller.position : null;

  @override
  void initState() {
    super.initState();
    _focus = RawFocusShown((on) => setState(() => _focused = on));
    _node.addListener(_focusMoved);
  }

  @override
  void didUpdateWidget(RawScrollArea old) {
    super.didUpdateWidget(old);
    if (old.focusNode == widget.focusNode) return;
    (old.focusNode ?? _own)?.removeListener(_focusMoved);
    _node.addListener(_focusMoved);
  }

  @override
  void dispose() {
    _hide?.cancel();
    _node.removeListener(_focusMoved);
    _own?.dispose();
    _focus.dispose();
    super.dispose();
  }

  // A setState that may come during layout: content that became shorter lets
  // the scroll view spring back to its end there.
  void _put(VoidCallback change) {
    if (SchedulerBinding.instance.schedulerPhase !=
        SchedulerPhase.persistentCallbacks) {
      return setState(change);
    }
    change();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != widget.axis) return false;
    if (n is ScrollStartNotification || n is ScrollUpdateNotification) {
      _hide?.cancel();
      if (!_scrolling) _put(() => _scrolling = true);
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
    if (isShortcutHeld) return KeyEventResult.ignored;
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

  // A wheel over the bar turns the page under it.
  void _wheel(PointerSignalEvent event) {
    final p = _position;
    if (event is! PointerScrollEvent || p == null) return;
    final way = widget.axis == Axis.vertical
        ? event.scrollDelta.dy
        : event.scrollDelta.dx;
    if (way == 0 || !p.physics.shouldAcceptUserOffset(p)) return;
    GestureBinding.instance.pointerSignalResolver.register(
      event,
      (_) => p.pointerScroll(
        axisDirectionIsReversed(p.axisDirection) ? -way : way,
      ),
    );
  }

  // What two fingers on a trackpad do there, as they do on the page.
  Widget _scrolls({required bool vertical, required Widget child}) {
    void start(DragStartDetails d) =>
        _fingers = _position?.drag(d, () => _fingers = null);
    void update(DragUpdateDetails d) => _fingers?.update(d);
    void end(DragEndDetails d) => _fingers?.end(d);
    void cancel() => _fingers?.cancel();
    return Listener(
      onPointerSignal: _wheel,
      child: GestureDetector(
        supportedDevices: const {PointerDeviceKind.trackpad},
        excludeFromSemantics: true,
        onVerticalDragStart: vertical ? start : null,
        onVerticalDragUpdate: vertical ? update : null,
        onVerticalDragEnd: vertical ? end : null,
        onVerticalDragCancel: vertical ? cancel : null,
        onHorizontalDragStart: vertical ? null : start,
        onHorizontalDragUpdate: vertical ? null : update,
        onHorizontalDragEnd: vertical ? null : end,
        onHorizontalDragCancel: vertical ? null : cancel,
        child: child,
      ),
    );
  }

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
      supportedDevices: controlDragDevices,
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
      child: _scrolls(
        vertical: vertical,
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
        focusNode: _node,
        autofocus: widget.autofocus && widget.focusable,
        canRequestFocus: widget.focusable,
        skipTraversal: !widget.focusable,
        // The named area says it is a tab stop, and when it has the focus.
        includeSemantics: widget.focusable,
        onKeyEvent: _key,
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
